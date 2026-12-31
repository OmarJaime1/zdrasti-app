# AUD-001 · audio catalog v1

All five samples are local 16-bit mono PCM WAV files, revision 1. Total size 239,988 bytes. Files live under app/audio. AudioCatalog in app/lib/audio_catalog.dart links only existing guided contexts. The listening activity uses the same three speech files. Each Bulgarian utterance is an internal synthetic draft pending native pronunciation, translation and teaching review.

| ID | File | Transcript or purpose | Seconds | Bytes |
|---|---|---|---:|---:|
| bg.metro | metro.wav | Извинете, къде е метрото? | 2.098 | 92552 |
| bg.right | right.wav | Надясно | 0.735 | 32442 |
| bg.water | water.wav | Вода, моля. | 1.081 | 47706 |
| effects.tap | tap.wav | Neutral guided check and settings cue | 0.200 | 3244 |
| music.breeze | breeze.wav | Nonmusical ambient loop for channel testing | 4.000 | 64044 |

## Sources and permissions

Speech was rendered locally under Node using [Echogarden’s eSpeak NG Emscripten build 0.3.5](https://www.npmjs.com/package/@echogarden/espeak-ng-emscripten/v/0.3.5), built-in Bulgarian formant voice zls/bg, language bg, rate 135. Each UTF-8 string above was synthesized once in table order, concatenating signed samples and peak-normalizing each file to 24000 at 22050 Hz. No microphone, cloned voice, recorded speaker, third-party voice database, MBROLA or hosted speech service. The engine is absent from application code, dependencies and release.

[The eSpeak NG project](https://github.com/espeak-ng/espeak-ng) documents the formant engine, its eSpeak origins and GPLv3-or-later software license. [Original author Jonathan Duddington’s WAV output clarification](https://sourceforge.net/p/espeak/discussion/538920/thread/c6944a60/) permits free use of generated speech. The distinction between engine and output also follows [GPLv3 section 2](https://github.com/espeak-ng/espeak-ng/blob/master/COPYING). These files contain synthesized output for the project’s own phrases. No engine code or voice data files are redistributed.

The two original temporary engineering fixtures were generated locally for Zdrasti at 8000 Hz with no sampled recordings, melodies or third-party assets. The breeze is seeded filtered noise under a squared sine window and the tap is a short decaying oscillator mixed with noise. Both peak at 4600. They require no third-party permissions or attribution. The loop tests music transport without committing to a soundtrack.

Playback uses [audioplayers 6.8.1](https://pub.dev/packages/audioplayers/versions/6.8.1), MIT, Blue Fire. Flutter packages dependency notices in assets/NOTICES. The lockfile records federated platform implementations and transitive dependencies. See DEVELOPMENT.md for verification limits.

## Owner playback review and release gate
Owner confirmed audio works but reported unnatural, Russian-sounding computerized pronunciation. All three eSpeak NG clips are rejected for production pronunciation quality; keep only as explicitly draft internal test fixtures pending replacement. AUD-002 must replace them with suitable original consenting native-speaker recordings or appropriately licensed high-quality Bulgarian synthesis, checked by a native speaker for pronunciation, stress, natural rhythm, intelligibility and teaching suitability. Record actual review identity/role, date, exact audio revision, transcript, permission and provenance; do not fabricate approvals. Preserve stable clip IDs where transcript is unchanged, bump audio revisions, rebuild the integrity manifest, and verify offline playback. No paid service or recording commitment without owner approval. Do not publish these clips to learners, use them in assessed listening, or expand their use as pronunciation models. Engineering approval of AUD-001 is not voice approval.
