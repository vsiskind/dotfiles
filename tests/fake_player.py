"""A pretend music player, so the island has a song to show."""
import os, sys
import gi
gi.require_version("Gio", "2.0")
from gi.repository import Gio, GLib

XML = """<node><interface name="org.mpris.MediaPlayer2"><property name="Identity" type="s" access="read"/><property name="DesktopEntry" type="s" access="read"/><property name="CanQuit" type="b" access="read"/><property name="CanRaise" type="b" access="read"/><property name="HasTrackList" type="b" access="read"/><property name="SupportedUriSchemes" type="as" access="read"/><property name="SupportedMimeTypes" type="as" access="read"/></interface>
<interface name="org.mpris.MediaPlayer2.Player"><method name="Next"/><method name="Previous"/><method name="PlayPause"/><method name="Play"/><method name="Pause"/><method name="Stop"/><method name="Seek"><arg type="x" direction="in"/></method><method name="SetPosition"><arg type="o" direction="in"/><arg type="x" direction="in"/></method><property name="PlaybackStatus" type="s" access="read"/><property name="Rate" type="d" access="readwrite"/><property name="Metadata" type="a{sv}" access="read"/><property name="Volume" type="d" access="readwrite"/><property name="Position" type="x" access="read"/><property name="MinimumRate" type="d" access="read"/><property name="MaximumRate" type="d" access="read"/><property name="CanGoNext" type="b" access="read"/><property name="CanGoPrevious" type="b" access="read"/><property name="CanPlay" type="b" access="read"/><property name="CanPause" type="b" access="read"/><property name="CanSeek" type="b" access="read"/><property name="CanControl" type="b" access="read"/></interface></node>"""
V = GLib.Variant
meta = {"mpris:trackid": V("o", "/t/1"), "mpris:length": V("x", 180000000), "mpris:artUrl": V("s", "file://" + sys.argv[1]), "xesam:title": V("s", "Rosewood"), "xesam:artist": V("as", ["Bonobo"])}
props = {"Identity": V("s", "Spotifast"), "DesktopEntry": V("s", "spotifast"), "CanQuit": V("b", False), "CanRaise": V("b", False), "HasTrackList": V("b", False), "SupportedUriSchemes": V("as", []), "SupportedMimeTypes": V("as", []), "PlaybackStatus": V("s", "Playing"), "Rate": V("d", 1), "Metadata": V("a{sv}", meta), "Volume": V("d", 1), "Position": V("x", 83000000), "MinimumRate": V("d", 1), "MaximumRate": V("d", 1), **{k: V("b", True) for k in ("CanGoNext", "CanGoPrevious", "CanPlay", "CanPause", "CanSeek", "CanControl")}}
node = Gio.DBusNodeInfo.new_for_xml(XML)


def ready(bus, _name):
    for i in node.interfaces:
        bus.register_object("/org/mpris/MediaPlayer2", i, lambda *a: a[-1].return_value(None), lambda c, s, p, f, n: props[n], None)


Gio.bus_own_name(Gio.BusType.SESSION, "org.mpris.MediaPlayer2.test", 0, ready, None, None)
GLib.MainLoop().run()
