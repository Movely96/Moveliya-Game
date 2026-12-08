#!/bin/bash
# Runs every time the lab starts (as root).
# Generates random web-portal passwords and a random flag, so none of them
# exist anywhere in the repository.
#   - plaintext portal password -> that user's hidden ~/.hidden/portal_access.txt
#   - password hashes + flag    -> $LAB_DIR (readable by the web server only)
# Optional: set FLAG in a .env file next to docker-compose.yml to fix the flag.
set -e

LAB_DIR="${LAB_DIR:-/lab}"
WEB_GROUP="${WEB_GROUP:-www-data}"

rand_pass () { head -c 64 /dev/urandom | tr -dc 'A-HJ-NP-Za-km-z2-9' | head -c 12; }
hash_pass () {   # SHA-512 crypt; PHP's password_verify() understands it
    local salt; salt="$(head -c 32 /dev/urandom | tr -dc 'A-Za-z0-9' | head -c 16)"
    perl -e 'print crypt($ARGV[0], q($6$).$ARGV[1].q($))' "$1" "$salt"
}

mkdir -p "$LAB_DIR"
chown root:"$WEB_GROUP" "$LAB_DIR"
chmod 750 "$LAB_DIR"          # lab users are not in this group -> cannot read it
umask 027
: > "$LAB_DIR/hashes.txt"

plant () {
    local name="$1" portal_user="$2" pass; pass="$(rand_pass)"
    install -d -m 700 -o "$name" -g "$name" "/home/$name/.hidden"
    cat > "/home/$name/.hidden/portal_access.txt" <<EOT
GCE Staff Portal - Access Notes

uni-web login:
username: $portal_user
password: $pass
EOT
    chown "$name:$name" "/home/$name/.hidden/portal_access.txt"
    chmod 644 "/home/$name/.hidden/portal_access.txt"
    chmod 755 "/home/$name/.hidden"
    printf '%s:%s\n' "$portal_user" "$(hash_pass "$pass")" >> "$LAB_DIR/hashes.txt"
}

plant nassit abdelmajid.nassit
plant mehdi  mehdi.medali
plant jannat jannat.lmilali

if [ -n "${FLAG:-}" ]; then
    printf '%s\n' "$FLAG" > "$LAB_DIR/flag.txt"
else
    printf 'FLAG{gce_exam_leaked_%s}\n' "$(head -c 16 /dev/urandom | od -An -tx1 | tr -d ' \n' | head -c 8)" > "$LAB_DIR/flag.txt"
fi
chown root:"$WEB_GROUP" "$LAB_DIR/hashes.txt" "$LAB_DIR/flag.txt"
chmod 640 "$LAB_DIR/hashes.txt" "$LAB_DIR/flag.txt"

echo "[*] Portal credentials and flag generated for this run."
