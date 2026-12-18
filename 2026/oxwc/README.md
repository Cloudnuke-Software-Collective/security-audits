# oxwc security audit

**Cloudnuke Software Collective**  /  Security Audit Team

18 December 2026  /  tonybanters/oxwc  /  Revision 5b44fa7

## Our assessment

We recommend fixing keyboard focus before the next release. In one test, we moved the pointer into a launcher that had requested exclusive keyboard input. The launcher received the pointer event, but a terminal behind it took keyboard focus. In another test, we returned to a fullscreen application and found that the window behind it had focus.

In both cases, a user could reasonably expect to be typing into the application in front of them. The risk is that private text or commands reach another application. We observed the focus changes. We did not observe disclosure of sensitive information.

## What we established

This report covers 12 findings. **We confirmed 11 and partially confirmed one.** The four focus defects deserve attention first because they can send input to an unexpected application. The remaining findings concern reliability and configuration.

## Scope and limits

We built oxwc with GCC 16, Meson and Ninja. Meson reported no project tests. We ran Foot, Fuzzel and Zenity on a 1920 × 1080 headless output with XWayland disabled. We also exercised the compositor callbacks with simulated monitors and input devices. Physical hotplug and live XWayland behavior remain untested.

## Release recommendation

Prioritize findings 01 through 04. Check that the application presented as active receives keyboard input, and that an empty workspace has no ordinary application focused. This report covers one revision and does not certify a release.

---

# Keyboard and pointer focus

## 01   Empty workspace retains keyboard focus

**Confirmed in Foot.** We switched away from a terminal to an empty workspace. The compositor reported no focused window, yet the terminal received its keyboard leave event only after a second application opened. Clear keyboard focus when there is no eligible window. A passing test should show the leave event at the workspace switch.

Source  src/server.c 620-645   /   Evidence  empty-tag.txt

## 02   Fullscreen window loses focus on return

**Confirmed in Foot.** We put Beta in fullscreen, changed workspaces and returned. Beta retained its fullscreen dimensions, but Alpha received keyboard focus. The focus search skips fullscreen windows. Give the visible fullscreen window priority when restoring focus. Check both a lone fullscreen window and one with other windows behind it.

Source  src/server.c 219-221, 447-455, 620-633   /   Evidence  events.txt

## 03   An exclusive launcher loses keyboard focus

**Confirmed in Fuzzel.** Fuzzel requested exclusive keyboard interaction and received focus. As the pointer entered the launcher, Fuzzel received a keyboard leave event and the terminal underneath received a matching enter event. Keep exclusive focus in effect until the launcher relinquishes it. Verify that moving across the launcher leaves keyboard focus unchanged.

Source  src/server.c 1173-1220   /   Evidence  events.txt, serial 9

## 04   Overlapping windows disagree about the active target

**Confirmed in Foot.** We placed two floating terminals over the same area. Beta received both mouse button events while Alpha received keyboard focus. The compositor and its input library search different window lists. Use the visible stacking order for both decisions. Repeat the test after raising each window in turn.

Source  src/server.c 1860-1873 and lib/owl/src/input.c 159-178   /   Evidence  events.txt

---

# Window and device state

## 05   Windows lose their monitor assignment

**Confirmed with simulated outputs.** After the last monitor disconnected, the window had no output. Reconnecting restored the active monitor but left the window unassigned and outside the compositor's visibility checks. Reattach unassigned windows when an output returns. Verify that existing windows can be focused again, including after a physical dock reconnect.

Source  src/server.c 1481-1532   /   Evidence  monitors/results.txt

## 06   Closing a window leaves its monitor without focus

**Confirmed with simulated outputs.** We focused A2, B1 and A1 in that order, then closed A1. The search stopped at B1 on the other monitor, leaving A2 visible but unfocused. Continue looking for an eligible window on monitor A. If none is in the history, check the remaining visible windows.

Source  src/server.c 1744-1752, 1802-1810   /   Evidence  monitors/results.txt

## 07   Activation requests are discarded

**Confirmed in the callback test.** The library registered and dispatched a resize callback once. It rejected the next event in the enumeration, activation, at both steps. Use a single event count for bounds checking and storage. Verify that a valid activation reaches the compositor once and remains subject to its focus policy.

Source  lib/owl/src/owl.c 90, 181   /   Evidence  monitors/results.txt

## 08   Interactive move and resize lose a button release

**Partly confirmed.** Zenity retained pointer focus during a move and received another press without an intervening release. A later click worked. The isolated tests also recorded a missing release during resize. We could not establish a permanently stuck button. Follow the xdg-shell requirement to withdraw pointer focus during the operation, then check that normal clicks resume.

Source  src/server.c 1240-1245 and lib/owl/protocols/xdg-shell.xml 725, 764   /   Evidence  input/results.txt, events.txt

## 09   A shortcut forwards an unmatched key release

**Confirmed with simulated input.** The shortcut handler consumed the Return press in Super+Return but forwarded its release to the seat. An unbound key produced both events. Track presses consumed by the compositor and suppress their matching releases. Include a shortcut that changes focus in the regression test.

Source  lib/owl/src/input.c 143-156 and src/server.c 1635   /   Evidence  input/results.txt

---

# Configuration and command-line behavior

## 10   Startup ignores the gap setting

**Confirmed in Foot.** With the default five-pixel gaps, the first window measured 960 × 1080. Reloading the same configuration changed it to 952 × 1070. Startup leaves the runtime gap flag unset. Initialize it from the configuration on first load. An unchanged reload should preserve the window dimensions.

Source  src/server.c 102-125, 1534-1539, 1612-1666   /   Evidence  events.txt

## 11   An invalid tag argument changes workspaces

**Confirmed through IPC.** With the second workspace selected, the command `oxwc-msg dispatch view-tag abc` returned success and selected the first workspace. Failed numeric conversion left the argument at zero, a valid index. Reject missing, malformed and out-of-range indices before dispatch. Verify that rejected commands leave the selected workspace unchanged.

Source  src/ipc.c 193-209   /   Evidence  cli.txt

## 12   Failed commands report success to scripts

**Confirmed in the command-line client.** An invalid layout printed an error but exited with status zero. A valid layout change also exited with zero. Scripts therefore cannot distinguish these outcomes by exit status. Return a nonzero status on command failure and test both responses.

Source  src/msg.c 61-68   /   Evidence  cli.txt

## Evidence and revision

The records in the evidence directory contain selected Wayland events, command output and isolated test results. A failed assertion records a deviation from the expected behavior. The monitor tests used synthetic outputs. The keyboard test recorded calls at the seat boundary.

**Reviewed commit**  5b44fa7aff28213b85b35ba06ddf2a39ed47b4a0
