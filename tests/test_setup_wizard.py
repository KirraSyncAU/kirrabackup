import sys, unittest
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import app
class SetupWizardTests(unittest.TestCase):
    def setUp(self):
        self.orig=(dict(app.CFG),app.CFG_PATH,app.DEMO)
        import tempfile
        self.td=tempfile.TemporaryDirectory()
        app.CFG={"jobs":[]}; app.CFG_PATH=Path(self.td.name)/"config.json"; app.DEMO=False
    def tearDown(self):
        app.CFG,app.CFG_PATH,app.DEMO=self.orig; self.td.cleanup()
    def test_wizard_create_admin_then_login(self):
        self.assertTrue(app.setup_state()["needs_setup"])
        self.assertTrue(app.setup_state()["fresh"])
        self.assertFalse(app.create_own_admin("rasel","short","short")["ok"])
        self.assertTrue(app.create_own_admin("rasel","longpassword","longpassword")["ok"])
        self.assertFalse(app.setup_state()["needs_setup"])
        self.assertTrue(app.setup_state()["has_admin"])
        rec=app.CFG["admin"]
        self.assertNotIn("longpassword",str(rec))
        self.assertTrue(app._check_pw("longpassword",rec))
        self.assertFalse(app._check_pw("wrongpassword",rec))
    def test_pages(self):
        src=Path(app.__file__).read_text()
        for tok in ("/setup","Setup wizard","Continue without login"):
            self.assertIn(tok,src)
if __name__=="__main__": unittest.main()
