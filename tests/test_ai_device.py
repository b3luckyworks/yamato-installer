import contextlib, io, pathlib, unittest
from unittest.mock import Mock, patch

ROOT = pathlib.Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "yamato-online.sh"
if not SCRIPT.exists():
    SCRIPT = ROOT / "install.sh"
SOURCE = SCRIPT.read_text().split("<<'YAMATO_DEVICE'\n",1)[1].split("\nYAMATO_DEVICE\n",1)[0]

class DeviceTest(unittest.TestCase):
    def setUp(self):
        self.mod = {"__name__":"test"}
        exec(SOURCE, self.mod)
        self.info = dict(device_code="private-device", user_code="TEST-CODE",
                         verification_uri="https://github.com/login/device", expires_in=900, interval=6)
        self.out = self.enterContext(contextlib.redirect_stderr(io.StringIO()))
        self.clock = self.mod["time"] = Mock()
        self.clock.monotonic.return_value = 0

    def request(self, *answers):
        self.mod["post"] = Mock(side_effect=[self.info, *answers])
        return self.mod["login"]()

    def test_device_grant(self):
        result = self.request(dict(error="authorization_pending"), dict(error="slow_down",interval=11),
                              dict(token_type="bearer",access_token="private-token",refresh_token="private-refresh"))
        self.assertEqual(result,"private-token")
        self.assertEqual([call.args[0] for call in self.clock.sleep.call_args_list],[6,6,11])
        self.assertIn("TEST-CODE",self.out.getvalue())
        self.assertNotIn("private-", self.out.getvalue())

    def test_denial_and_expiry(self):
        for error in ("access_denied","expired_token"):
            with self.assertRaises(SystemExit):
                self.request(dict(error=error))
        self.info["expires_in"] = 1
        with self.assertRaises(SystemExit):
            self.request()
        self.mod["post"].assert_called_once_with("device/code")

    def test_invalid_reply(self):
        for key, bad in [("verification_uri","https://example.com"),("user_code","TEST-ABCD\x1b")]:
            with patch.dict(self.info,{key:bad}), self.assertRaises(ValueError):
                self.request()
        with self.assertRaises(ValueError):
            self.request(dict(error="unknown"))

    def test_qr(self):
        self.mod["draw"]()
        lines=self.out.getvalue().splitlines()
        self.assertEqual(len(lines),19)
        for line in lines:
            self.assertTrue(line.startswith("\033[30;107m    ") and line.endswith("    \033[0m"))
            self.assertEqual(len(line.split("m")[1].split("\033")[0]),37)

    def test_cancel(self):
        with self.assertRaises(KeyboardInterrupt):
            self.request(KeyboardInterrupt())

    def test_pipe_without_gh(self):
        import subprocess
        # Run the actual shell wrapper through a pipe. Stub both network boundaries.
        code = SCRIPT.read_text().replace('        print(login())',
            '        post =  lambda path, **kw: ' + repr(self.info) +
            ' if path == "device/code" else dict(access_token="ghu_fixture",token_type="bearer")\n'
            '        time.sleep = lambda seconds: None\n        print(login())')
        stub = """
gh() { return 1; }
curl() {
    local header
    read -r header
    [[ "$header" == "Authorization: Bearer ghu_fixture" ]] || exit 71
    echo test_download >&2
    return 22
}
"""
        out=subprocess.run(["bash","-s","--","--check"],input=stub+code,
                           text=True,capture_output=True,timeout=10)
        self.assertNotEqual(out.returncode,0)
        self.assertIn("TEST-CODE",out.stderr)
        self.assertIn("test_download",out.stderr)
        self.assertNotIn("ghu_fixture",out.stdout+out.stderr)
        self.assertNotIn("private-device",out.stdout+out.stderr)

if __name__ == "__main__":
    unittest.main()
