#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
آینهٔ بیلد-تایمِ ProfileBuilder آنتن‌یار.

اپ iOS پروفایل‌ها را در لحظه (روی گوشی) از روی Carriers.json می‌سازد و هیچ فایل
.mobileconfig آماده‌ای در سورس نیست. ورک‌فلو قدیمی بیلد (build-ipa.yml نسخهٔ v1.0.0)
در گام «Verify IPA contents» وجود شش نام قدیمی anten-<id>.mobileconfig را داخل IPA
بررسی می‌کند؛ این اسکریپت همان پروفایل‌ها را از همان دادهٔ زنده و با همان ساختار
ProfileBuilder (PayloadOrganization: AntenHelper، ir.antenhelper.profile.<UUID>)
در مرحلهٔ بیلد تولید می‌کند تا قرارداد بررسی IPA بدون دست‌زدن به workflow برقرار بماند.

Usage: generate_buildtime_profiles.py <Carriers.json> <AntenHelper.app dir>
"""
import json
import os
import sys
import uuid

LEGACY_IDS = ["mci", "irancell", "rightel", "shatel", "samantel", "aptel"]


def esc(value: str) -> str:
    return (
        value.replace("&", "&amp;")
        .replace("<", "&lt;")
        .replace(">", "&gt;")
        .replace('"', "&quot;")
        .replace("'", "&apos;")
    )


def line(indent: int, text: str) -> str:
    return "\t" * indent + text + "\n"


def key_string(indent: int, key: str, value: str) -> str:
    return line(indent, "<key>%s</key>" % esc(key)) + line(
        indent, "<string>%s</string>" % esc(value)
    )


def key_int(indent: int, key: str, value: int) -> str:
    return line(indent, "<key>%s</key>" % esc(key)) + line(
        indent, "<integer>%d</integer>" % value
    )


def protocol_label(mask: int) -> str:
    return {1: "IPv4", 2: "IPv6"}.get(mask, "IPv4 + IPv6")


def profile_xml(c: dict) -> str:
    fa = c["faName"]
    plmn = "%s-%s" % (c["mcc"], c["mnc"])
    mask = int(c["allowedProtocolMask"])
    consent = (
        "این پروفایل را آنتن‌یار (AntenHelper) روی همین گوشی می‌سازد و تنظیمات شبکهٔ سلولی (APN) اپراتور %s با PLMN %s را برای سیم‌کارت دادهٔ انتخاب‌شده اعمال می‌کند. با حذف پروفایل، همین تنظیمات هم حذف می‌شود. فقط روی گوشی خودت نصبش کن."
        % (fa, plmn)
    )
    payload_desc = "APN: %s · %s · احراز هویت %s — ساخته‌شده در لحظه توسط آنتن‌یار · دادهٔ %s" % (
        c["apn"],
        protocol_label(mask),
        c["auth"],
        c["updatedAt"],
    )
    profile_desc = (
        "پروفایل دادهٔ سلولی %s (%s) — APN %s — PLMN %s — سازنده: آنتن‌یار — بدون هیچ VPN یا پروکسی."
        % (fa, c["enName"], c["apn"], plmn)
    )

    out = ""
    out += '<?xml version="1.0" encoding="UTF-8"?>\n'
    out += '<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">\n'
    out += '<plist version="1.0">\n'
    out += line(0, "<dict>")

    out += line(1, "<key>ConsentText</key>")
    out += line(1, "<dict>")
    out += line(2, "<key>default</key>")
    out += line(2, "<string>%s</string>" % esc(consent))
    out += line(1, "</dict>")

    out += line(1, "<key>PayloadContent</key>")
    out += line(1, "<array>")
    out += line(2, "<dict>")

    out += line(3, "<key>APNs</key>")
    out += line(3, "<array>")
    out += line(4, "<dict>")
    out += key_int(5, "AllowedProtocolMask", mask)
    out += key_int(5, "AllowedProtocolMaskInDomesticRoaming", mask)
    out += key_int(5, "AllowedProtocolMaskInRoaming", mask)
    out += key_string(5, "AuthenticationType", c["auth"])
    out += line(5, "<key>EnableXLAT464</key>")
    out += line(5, "<false/>")
    out += key_string(5, "Name", c["apn"])
    if c.get("username"):
        out += key_string(5, "Username", c["username"])
    if c.get("password"):
        out += key_string(5, "Password", c["password"])
    out += line(4, "</dict>")
    out += line(3, "</array>")

    if c.get("attachAPN"):
        out += line(3, "<key>AttachAPN</key>")
        out += line(3, "<dict>")
        out += key_int(4, "AllowedProtocolMask", mask)
        out += key_string(4, "AuthenticationType", c.get("attachAuth") or c["auth"])
        out += key_string(4, "Name", c["attachAPN"])
        if c.get("username"):
            out += key_string(4, "Username", c["username"])
        if c.get("password"):
            out += key_string(4, "Password", c["password"])
        out += line(3, "</dict>")

    out += key_string(3, "PayloadDescription", payload_desc)
    out += key_string(3, "PayloadDisplayName", "آنتن‌یار — %s (Cellular)" % fa)
    out += key_string(3, "PayloadIdentifier", "ir.antenhelper.cellular." + c["cellularUUID"].upper())
    out += key_string(3, "PayloadType", "com.apple.cellular")
    out += key_string(3, "PayloadUUID", c["cellularUUID"].upper())
    out += key_int(3, "PayloadVersion", 1)

    out += line(2, "</dict>")
    out += line(1, "</array>")

    out += key_string(1, "PayloadDescription", profile_desc)
    out += key_string(1, "PayloadDisplayName", "آنتن‌یار — %s" % fa)
    out += key_string(1, "PayloadIdentifier", "ir.antenhelper.profile." + c["profileUUID"].upper())
    out += key_string(1, "PayloadOrganization", "AntenHelper")
    out += line(1, "<key>PayloadRemovalDisallowed</key>")
    out += line(1, "<false/>")
    out += key_string(1, "PayloadType", "Configuration")
    out += key_string(1, "PayloadUUID", c["profileUUID"].upper())
    out += key_int(1, "PayloadVersion", 1)

    out += line(0, "</dict>")
    out += "</plist>\n"
    return out


def main() -> int:
    if len(sys.argv) != 3:
        print("usage: generate_buildtime_profiles.py <Carriers.json> <app dir>", file=sys.stderr)
        return 2
    json_path, app_dir = sys.argv[1], sys.argv[2]
    with open(json_path, "r", encoding="utf-8") as fh:
        db = json.load(fh)

    carriers = db.get("carriers") or []
    if len(carriers) < 6:
        print("Carriers.json: too few carriers", file=sys.stderr)
        return 1

    seen_ids, seen_uuids = set(), set()
    for c in carriers:
        for key in ("id", "faName", "enName", "mcc", "mnc", "apn", "auth", "accentHex", "profileUUID", "cellularUUID"):
            if not c.get(key):
                print("Carriers.json: carrier %r missing %s" % (c.get("id"), key), file=sys.stderr)
                return 1
        if c["id"] in seen_ids:
            print("Carriers.json: duplicate id %s" % c["id"], file=sys.stderr)
            return 1
        seen_ids.add(c["id"])
        for key in ("profileUUID", "cellularUUID"):
            if c[key] in seen_uuids:
                print("Carriers.json: duplicate uuid %s" % c[key], file=sys.stderr)
                return 1
            seen_uuids.add(c[key])
        if c["allowedProtocolMask"] not in (1, 2, 3) or c["auth"] not in ("PAP", "CHAP") or c["mcc"] != "432":
            print("Carriers.json: invalid carrier %s" % c["id"], file=sys.stderr)
            return 1
        for key in ("profileUUID", "cellularUUID"):
            uuid.UUID(c[key])

    if not os.path.isdir(app_dir):
        print("app bundle not found: %s" % app_dir, file=sys.stderr)
        return 1

    by_id = {c["id"]: c for c in carriers}
    missing = [cid for cid in LEGACY_IDS if cid not in by_id]
    if missing:
        print("Carriers.json: missing required carriers %s" % missing, file=sys.stderr)
        return 1

    for cid in LEGACY_IDS:
        out_path = os.path.join(app_dir, "anten-%s.mobileconfig" % cid)
        with open(out_path, "w", encoding="utf-8") as fh:
            fh.write(profile_xml(by_id[cid]))
        print("generated", out_path)

    print("Carriers.json OK: %d carriers, %d other networks" % (len(carriers), len(db.get("otherNetworks") or [])))
    return 0


if __name__ == "__main__":
    sys.exit(main())
