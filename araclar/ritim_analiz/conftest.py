"""pytest yapılandırması (uygulayıcı).

- `yavas` işareti: gerçek model/şarkı ile çalışan testler (`-m "not yavas"` ile atlanır).
- Geçici test dizinleri `build/ritim/pytest_tmp` altında tutulur; `build/` gitignore'da
  olduğundan `pytest-of-*` gibi artıklar repoda görünmez.
"""

from pathlib import Path

KOK = Path(__file__).resolve().parents[2]


def pytest_configure(config):
    config.addinivalue_line("markers", "yavas: gerçek model/şarkı ile çalışan yavaş testler")
    if not config.option.basetemp:
        config.option.basetemp = str(KOK / "build" / "ritim" / "pytest_tmp")
