# Public datasets for practice (Chapter 2, "Where to Get Real Data")

These are links only. Nothing is re-hosted here, because each source has its own licence. Check the licence before you reuse anything.

**Handle with care:**
- Some of these sets trigger antivirus, because they contain attack tools or real malware.
- Download them during the build, while the machine still has its NAT adapter. Unpack them inside the analysis machine only after the NAT adapter is gone.
- Never switch off your host's antivirus to make a download work.

| Dataset | What it is | Link | Licence (as listed, 2026-11-07) | Notes |
|---|---|---|---|---|
| EVTX-ATTACK-SAMPLES | Windows event logs mapped to MITRE ATT&CK techniques | https://github.com/sbousseaden/EVTX-ATTACK-SAMPLES | GPL-3.0 | Not updated since January 2023. Its folders use older ATT&CK tactic names, so check the labels against the current ATT&CK |
| hayabusa-sample-evtx | The Hayabusa team's sample logs. Use it to check that your Hayabusa install works, and for the second run of the practice loop | https://github.com/Yamato-Security/hayabusa-sample-evtx | No licence file | Also contains EVTX-ATTACK-SAMPLES. Its README warns that antivirus may flag it |
| Security Datasets (formerly Mordor) | Mostly single-technique recordings, plus full simulated intrusions such as the APT29 and APT3 emulations | https://github.com/OTRF/Security-Datasets | MIT | Last updated September 2023 |
| Volatility memory samples list | An old list of public memory images | https://github.com/volatilityfoundation/volatility/wiki/Memory-Samples | Varies per image | The list is archived and many links are dead or now lead somewhere else. Most Windows images are from the XP era, and several contain real malware. Open them only inside the isolated analysis machine, and skip any link that lands on an unexpected site |
| NIST CFReDS | Disk images and complete scenarios | https://cfreds.nist.gov/ | US Government | The Hacking Case contains hacking tools |
| Digital Corpora | Disk images and complete scenarios | https://digitalcorpora.org/ | Varies | |

For a current memory image, capture one from your own lab's Windows 11 machine.
