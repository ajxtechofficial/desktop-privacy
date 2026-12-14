imports.gi.versions.Clutter = '0';
const {Atk, Clutter, Gio, GLib} = imports.gi;
const Params = imports.misc.params;
// Cinnamon installs this formatter during shell initialization.
String.prototype.format = imports.format.format;
const visibility = imports.visibility;

function equal(actual, expected, message) {
    if (actual !== expected)
        throw new Error(`${message}: expected ${expected}, got ${actual}`);
}

class MenuItem {
    constructor(label, options) {
        this.text = label;
        // Mirror PopupBaseMenuItem's constructor options and use Cinnamon's strict parser.
        this.options = Params.parse(options, {
            reactive: true,
            activate: true,
            hover: true,
            sensitive: true,
            style_class: null,
            focusOnHover: true,
        });
        this.actor = {can_focus: this.options.reactive};
    }
    setLabel(text) { this.text = text; }
    setSensitive(sensitive) { this.sensitive = sensitive; }
    connect(_signal, handler) { this.activate = handler; }
}

class TextIconApplet {
    constructor(...args) { this._init(...args); }
    _init() {
        this.actor = {
            set_can_focus: focusable => this.focusable = focusable,
            set_accessible_role: role => this.role = role,
            set_accessible_name: name => this.accessibleName = name,
            connect: (_signal, handler) => { this.keyHandler = handler; return 17; },
            disconnect: id => { equal(id, 17, 'Disconnect keyboard signal'); this.keyHandler = null; },
        };
        this.menu = [];
        this._applet_context_menu = {
            addMenuItem: item => this.menu.push(item),
            toggle: () => this.menuOpened = !this.menuOpened,
        };
    }
    _(message) { return imports.gettext.dgettext('desktop-privacy@ajxtech', message); }
    finalizeContextMenu() {
        this.context_menu_item_about = {label: {set_text: text => this.about = text}};
    }
    setAllowedLayout(layout) { this.allowedLayout = layout; }
    set_show_label_in_vertical_panels(show) { this.verticalLabel = show; }
    set_applet_icon_symbolic_path(path) { this.icon = path; }
    set_applet_label(label) { this.panelLabel = label; }
    set_applet_tooltip(tooltip) { this.tooltip = tooltip; }
}

if (GLib.getenv('GSETTINGS_BACKEND') !== 'memory')
    throw new Error('Run this test with the isolated memory GSettings backend.');

const directory = ARGV[0];
const [, bytes] = GLib.file_get_contents(`${directory}/applet.js`);
const [, schemaBytes] = GLib.file_get_contents(`${directory}/settings-schema.json`);
const schema = JSON.parse(new TextDecoder().decode(schemaBytes));
const preferences = Object.fromEntries(Object.entries(schema).map(([key, setting]) => [key, setting.default]));
let activeSettings;
let rejectBinding = '';
let failPreferenceWrites = false;
const errors = [];
class AppletSettings {
    constructor(applet) {
        this.applet = applet;
        this.isReady = true;
        this.callbacks = new Map();
        this.properties = [];
        activeSettings = this;
    }
    bind(key, property, callback) {
        if (key === rejectBinding)
            return false;
        this.properties.push(property);
        Object.defineProperty(this.applet, property, {
            get: () => preferences[key],
            set: value => {
                if (preferences[key] === value)
                    return;
                preferences[key] = value;
                if (failPreferenceWrites)
                    throw new Error('Unable to write preferences');
            },
            configurable: true,
        });
        this.callbacks.set(key, callback);
        return true;
    }
    getValue(key) { return preferences[key]; }
    setValue(key, value) { preferences[key] = value; this.callbacks.get(key)?.call(this.applet); }
    finalize() {
        for (const property of this.properties)
            delete this.applet[property];
        this.callbacks.clear();
        activeSettings = null;
    }
}
const load = new Function('imports', 'require', 'global', `${new TextDecoder().decode(bytes)}; return main;`);
const native = new Gio.Settings({schema_id: 'org.nemo.desktop'});
const hotkeys = new Map();
const notifications = [];
let rejectShortcut = false;
const ui = {
    applet: {TextIconApplet, AllowedLayout: {BOTH: 'both'}},
    main: {
        keybindingManager: {
            addHotKey: (name, keys, callback) => {
                if (rejectShortcut)
                    return false;
                hotkeys.set(name, {keys, callback});
                return true;
            },
            removeHotKey: name => hotkeys.delete(name),
        },
        notify: (_title, message) => notifications.push(message),
    },
    popupMenu: {PopupMenuItem: MenuItem},
    settings: {AppletSettings},
};
const repeated = Clutter.EventFlags.FLAG_REPEATED;
equal(typeof Clutter.Event.prototype.get_flags, 'function', 'Muffin event flags accessor');
equal(typeof Clutter.get_current_event, 'function', 'Muffin current event accessor');
let currentEvent = null;
const testClutter = Object.create(Clutter, {
    get_current_event: {value: () => currentEvent},
});
function dispatchShortcut(callback, flags, stageDispatch = false) {
    currentEvent = {get_flags: () => flags};
    try {
        if (stageDispatch)
            callback(null, null, {get_name: () => 'shortcut', get_mask: () => 0});
        else
            callback(null, null, null, {get_name: () => 'shortcut'});
    } finally {
        currentEvent = null;
    }
}
const testImports = {gi: {Atk, GLib, Clutter: testClutter}, ui};
const logger = {logError: (message, error) => errors.push([message, error])};
const main = load(testImports, () => visibility, logger);
const applet = main({path: directory, uuid: 'desktop-privacy@ajxtech'}, 0, 24, 1);
applet.finalizeContextMenu();
applet.on_applet_added_to_panel();

const originalSettings = activeSettings;
applet.on_applet_added_to_panel();
equal(activeSettings, originalSettings, 'Repositioning a live applet keeps its settings and subscriptions');

equal(applet.tooltip, 'Desktop icons visible — click to hide', 'Initial tooltip');
equal(applet.accessibleName, 'Desktop icons visible · Hide desktop icons', 'Accessible name gives state and action');
equal(applet.role, Atk.Role.PUSH_BUTTON, 'Accessible button role');
equal(applet.focusable, true, 'Actor is focusable');
equal(applet.about, 'About Desktop Privacy', 'Native about label');
equal(applet.allowedLayout, 'both', 'Horizontal and vertical panels');
equal(applet.verticalLabel, false, 'Status label stays out of vertical panels');
equal(applet.panelLabel, '', 'Panel text is off by default');
equal(applet.icon.endsWith('/visible-symbolic.svg'), true, 'Visible icon');
equal(applet.menu[0].options.reactive, false, 'Status row is informational');
equal(applet.menu[0].actor.can_focus, false, 'Status row is skipped by keyboard focus');
equal(applet.menu[1].actor.can_focus, true, 'Toggle action is keyboard focusable');
equal(applet.menu[1].text, 'Hide desktop icons', 'Hide action');
equal(hotkeys.size, 0, 'No shortcut is registered by default');

applet.on_applet_clicked();
equal(native.get_string('desktop-layout'), 'false::false', 'Left click hides');
equal(applet.icon.endsWith('/hidden-symbolic.svg'), true, 'Hidden icon');
equal(applet.tooltip, 'Desktop icons hidden — click to restore', 'Hidden tooltip');
equal(applet.menu[1].text, 'Show desktop icons', 'Restore action');
equal(notifications.length, 0, 'Notifications are off by default');
applet.menu[1].activate();
equal(native.get_string('desktop-layout'), 'true::false', 'Context menu restores');

applet.keyHandler(null, {get_key_symbol: () => Clutter.KEY_Return});
equal(native.get_string('desktop-layout'), 'false::false', 'Enter toggles while focused');
applet.keyHandler(null, {get_key_symbol: () => Clutter.KEY_Menu});
equal(applet.menuOpened, true, 'Menu key opens context menu');
function releaseKey(symbol, state = 0) {
    return applet.keyHandler(null, {get_key_symbol: () => symbol, get_state: () => state});
}
equal(releaseKey(Clutter.KEY_F10), Clutter.EVENT_PROPAGATE, 'Unmodified F10 propagates');
equal(releaseKey(Clutter.KEY_Tab), Clutter.EVENT_PROPAGATE, 'Tab remains available to focus navigation');
equal(releaseKey(Clutter.KEY_F10, Clutter.ModifierType.SHIFT_MASK), Clutter.EVENT_STOP, 'Shift+F10 handled');
equal(applet.menuOpened, false, 'Shift+F10 toggles the context menu');
equal(releaseKey(Clutter.KEY_space), Clutter.EVENT_STOP, 'Space handled');
equal(native.get_string('desktop-layout'), 'true::false', 'Space restores icons');
equal(releaseKey(Clutter.KEY_KP_Enter), Clutter.EVENT_STOP, 'Keypad Enter handled');
equal(native.get_string('desktop-layout'), 'false::false', 'Keypad Enter hides icons');

native.set_string('desktop-layout', 'true::true');
equal(applet.tooltip, 'Desktop icons visible — click to hide', 'External layout refreshes UI');
native.set_boolean('show-desktop-icons', false);
equal(applet.icon.endsWith('/unavailable-symbolic.svg'), true, 'Unavailable icon');
equal(applet.menu[1].sensitive, false, 'Unavailable action is disabled');
equal(applet.tooltip.includes('autostart'), true, 'Unavailable tooltip explains problem');

native.set_boolean('show-desktop-icons', true);
activeSettings.setValue('show-status-text', true);
equal(applet.panelLabel, 'Visible', 'Optional panel status updates');
activeSettings.setValue('notify-on-toggle', true);
activeSettings.setValue('toggle-shortcut', '<Control><Alt>h::');
let [{keys, callback}] = hotkeys.values();
equal(keys, '<Control><Alt>h', 'Optional accelerator is registered');
dispatchShortcut(callback, 0);
equal(native.get_string('desktop-layout'), 'false::false', 'Shortcut toggles');
equal(applet.panelLabel, 'Hidden', 'Panel status follows shortcut');
equal(notifications.at(-1), 'Desktop icons hidden', 'Enabled notification follows confirmed toggle');
for (let repeat = 0; repeat < 20; repeat++) {
    dispatchShortcut(callback, repeated, repeat % 2 === 0);
    equal(native.get_string('desktop-layout'), 'false::false', 'Holding shortcut does not reverse the toggle');
    equal(notifications.length, 1, 'Repeats do not notify');
}
dispatchShortcut(callback, 0, true);
equal(native.get_string('desktop-layout'), 'true::true', 'Next deliberate press restores immediately');
dispatchShortcut(callback, 0);
equal(native.get_string('desktop-layout'), 'false::false', 'Rapid deliberate press hides immediately');
equal(notifications.length, 3, 'Each deliberate press notifies once');
equal(activeSettings.getValue('restore-layout'), 'true::true', 'Monitor layout is persisted before hiding');

rejectShortcut = true;
activeSettings.setValue('toggle-shortcut', '<Control><Alt>j');
equal(hotkeys.size, 0, 'Changing shortcut unregisters old accelerator');
equal(applet.menu[0].text.includes('Could not register'), true, 'Registration failure shown in context menu');
activeSettings.setValue('toggle-shortcut', '');
equal(applet.menu[0].text.includes('Could not register'), false, 'Clearing shortcut clears error');
rejectShortcut = false;
activeSettings.setValue('toggle-shortcut', '<Control><Alt>j');
equal(hotkeys.size, 1, 'Replacement accelerator registered');

applet.on_applet_removed_from_panel();
equal(native.get_string('desktop-layout'), 'false::false', 'Removal keeps icons hidden');
equal(applet.keyHandler, null, 'Keyboard handler released');
equal(activeSettings, null, 'Preferences finalized');
equal(hotkeys.size, 0, 'Hotkey unregistered on removal');

const restored = main({path: directory, uuid: 'desktop-privacy@ajxtech'}, 0, 24, 2);
restored.on_applet_added_to_panel();
equal(restored.tooltip, 'Desktop icons hidden — click to restore', 'Re-added applet reads current visibility');
restored.on_applet_clicked();
equal(native.get_string('desktop-layout'), 'true::true', 'Re-added applet restores persisted monitor layout');
restored.on_applet_clicked();
equal(native.get_string('desktop-layout'), 'false::false', 'Reset test starts with icons hidden');
for (const [key, setting] of Object.entries(schema))
    activeSettings.setValue(key, setting.default);
equal(native.get_string('desktop-layout'), 'false::false', 'Reset leaves Nemo layout untouched');
equal(restored.panelLabel, '', 'Reset returns to icon-only mode');
equal(hotkeys.size, 0, 'Reset unregisters the shortcut');
const notificationsAfterReset = notifications.length;
restored.on_applet_clicked();
equal(native.get_string('desktop-layout'), 'true::false', 'Reset clears remembered layout without reloading the applet');
equal(notifications.length, notificationsAfterReset, 'Reset disables notifications');
restored.on_applet_removed_from_panel();

restored.on_applet_removed_from_panel();
equal(errors.length, 0, 'Normal operation releases each resource once without errors');

rejectBinding = 'restore-layout';
const partial = main({path: directory, uuid: 'desktop-privacy@ajxtech'}, 0, 24, 3);
partial.on_applet_added_to_panel();
partial.on_applet_clicked();
equal(native.get_string('desktop-layout'), 'true::false', 'Missing restore binding prevents hiding');
equal(partial.tooltip, 'Could not save the previous monitor layout.', 'Save failure explained');
equal(partial.menu[0].text.includes('Could not load'), true, 'Partial settings failure is visible');
partial.on_applet_removed_from_panel();

rejectBinding = '';
const retry = main({path: directory, uuid: 'desktop-privacy@ajxtech'}, 0, 24, 4);
retry.on_applet_added_to_panel();
native.set_string('desktop-layout', 'false::true');
failPreferenceWrites = true;
retry.on_applet_clicked();
retry.on_applet_clicked();
equal(native.get_string('desktop-layout'), 'false::true', 'Persistent save failure keeps icons on other displays');
equal(errors.some(([, error]) => error?.message === 'Unable to write preferences'), true, 'Save error logged');
failPreferenceWrites = false;
retry.on_applet_clicked();
equal(native.get_string('desktop-layout'), 'false::false', 'Hide succeeds after a failed save is retried');
retry.on_applet_clicked();
equal(native.get_string('desktop-layout'), 'false::true', 'Retry preserves the original monitor layout');

const settingsToRelease = activeSettings;
const finalize = settingsToRelease.finalize;
settingsToRelease.finalize = () => { throw new Error('Injected finalization failure'); };
retry.on_applet_removed_from_panel();
equal(retry.keyHandler, null, 'Keyboard released despite settings failure');
equal(retry._visibility, null, 'Nemo signals released despite settings failure');
settingsToRelease.finalize = finalize;
retry.on_applet_removed_from_panel();
equal(activeSettings, null, 'Failed cleanup can be retried');

native.set_string('desktop-layout', 'true::true');
equal(applet.tooltip, 'Desktop icons hidden — click to restore', 'Removed applet receives no further updates');
let disconnected = false;
class PartialWatcher {
    watch() { throw new Error('Injected subscription failure'); }
    destroy() { disconnected = true; }
}
const partialMain = load(testImports, () => ({DesktopVisibility: PartialWatcher}), logger);
const unavailable = partialMain({path: directory, uuid: 'desktop-privacy@ajxtech'}, 0, 24, 5);
unavailable.on_applet_added_to_panel();
equal(disconnected, true, 'Failed subscription releases the partially initialized watcher');
equal(unavailable.tooltip, 'Desktop Privacy unavailable — Injected subscription failure', 'Startup diagnostic');
equal(unavailable.menu[1].sensitive, false, 'Failed subscription disables toggle action');
unavailable.on_applet_removed_from_panel();
print('Panel applet controller tests passed (mock Cinnamon UI and real in-memory Gio).');
