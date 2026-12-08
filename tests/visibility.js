const {Gio, GLib} = imports.gi;
const {DesktopVisibility} = imports.visibility;

function equal(actual, expected, message) {
    if (actual !== expected)
        throw new Error(`${message}: expected ${expected}, got ${actual}`);
}

if (GLib.getenv('GSETTINGS_BACKEND') !== 'memory')
    throw new Error('Run this test with the isolated memory GSettings backend.');

let missing = false;
try {
    new DesktopVisibility(null);
} catch (error) {
    missing = error.message.includes('unavailable');
}
equal(missing, true, 'Missing schema is handled');

const subject = new DesktopVisibility();
const external = new Gio.Settings({schema_id: 'org.nemo.desktop'});
const key = 'desktop-layout';
let latest;
let events = 0;
let saved;

subject.watch(() => {
    latest = subject.read();
    events++;
});
equal(subject.read().visible, true, 'Read initial visibility');

for (const layout of ['true::false', 'true::true', 'false::true']) {
    external.set_string(key, layout);
    equal(subject.toggle(saved, value => saved = value).visible, false, 'Toggle hides');
    equal(latest.visible, false, 'Hide signal');
    equal(saved, layout, 'Original monitor layout is remembered');
    equal(external.get_string(key), 'false::false', 'Hidden layout read from another Gio.Settings');
    equal(subject.toggle(saved, () => {}).layout, layout, 'Restore original monitor layout');
    equal(latest.visible, true, 'Restore signal');
}

external.set_string(key, 'false::false');
equal(latest.visible, false, 'External layout change is observed');
equal(subject.toggle('invalid', () => {}).layout, 'true::false', 'Restore defaults to primary');

external.set_string(key, 'invalid');
equal(subject.read().visible, null, 'Unknown layout is flagged');
equal(subject.toggle(null, () => {}).changed, false, 'Unknown layout is not overwritten');
external.set_string(key, 'true::false');

external.set_boolean('show-desktop-icons', false);
equal(latest.visible, null, 'Autostart change is observed');
equal(subject.toggle(null, () => {}).changed, false, 'Disabled autostart prevents toggling');
equal(external.get_string(key), 'true::false', 'Disabled autostart leaves layout alone');
external.set_boolean('show-desktop-icons', true);

subject.destroy();
const eventsAtRemoval = events;
external.set_string(key, 'false::false');
equal(events, eventsAtRemoval, 'Signals are disconnected on removal');

const failureCases = new DesktopVisibility();
let writes = 0;
failureCases._settings = {
    get_string: () => 'true::false',
    get_boolean: () => true,
    is_writable: () => false,
    set_string: () => { writes++; return false; },
};
equal(failureCases.read().problem.includes('read-only'), true, 'Policy lock is explained');
equal(failureCases.toggle(null, () => {}).changed, false, 'Locked layout is not changed');
equal(writes, 0, 'Locked setting is not written');
failureCases._settings.is_writable = () => true;
for (const [acceptsWrite, expected] of [[false, 'Could not change'], [true, 'did not confirm']]) {
    failureCases._settings.set_string = () => acceptsWrite;
    let message = '';
    try {
        failureCases.toggle(null, () => {});
    } catch (error) {
        message = error.message;
    }
    equal(message.includes(expected), true, 'Backend failure is reported');
}
failureCases.destroy();
print('Gio visibility tests passed (in-memory backend).');
