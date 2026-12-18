# Test records for oxwc

These records accompany the [audit](../README.md) of [revision 5b44fa7](https://github.com/tonybanters/oxwc/tree/5b44fa7aff28213b85b35ba06ddf2a39ed47b4a0). They contain selected output. We replaced temporary file paths and memory addresses with descriptive labels.

| Findings | Record | What to look for |
| --- | --- | --- |
| 01 | [Empty workspace](empty-tag.txt) | Alpha receives its leave event when Beta opens. |
| 02, 10 | [Wayland events](events.txt), fullscreen | Window sizes before and after reload, then keyboard serial 5. |
| 03 | [Wayland events](events.txt), launcher | Compare serial 9 across Fuzzel and Alpha. |
| 04 | [Wayland events](events.txt), overlap | Compare keyboard serial 6 with the pointer events on Beta. |
| 05, 06, 07 | [Monitor and activation tests](monitors/results.txt) | The tests use simulated outputs. Resize is the control for activation. |
| 08 | [Wayland events](events.txt), move | Zenity receives a second press. Button state 1 means pressed and 0 means released. |
| 08, 09 | [Input tests](input/results.txt) | The tests record calls to the seat. An ordinary click and an unbound key serve as controls. |
| 11, 12 | [Command output](cli.txt) | Compare the selected workspace and exit status after each command. |

The Wayland traces group events by client. Use the timestamps to compare clients within a run. Alpha and Beta are Foot terminals.

In the isolated tests, FAIL marks a difference from the expected behavior. A missing button release alone does not establish a stuck button. The live move trace also lacks a pointer leave event.
