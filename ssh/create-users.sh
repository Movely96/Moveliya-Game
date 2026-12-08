#!/bin/bash
# Creates the three lab accounts and their home content. Shared by the Docker
# image build and by vm-setup/setup.sh. The web-portal credentials are NOT here:
# plant-portal.sh generates them randomly each time the lab starts.
# Run as root (Docker) or via sudo (VM).
set -e

create_user () {
    local name="$1" hash="$2"
    id "$name" >/dev/null 2>&1 || useradd -m -s /bin/bash "$name"
    echo "$name:$hash" | chpasswd -e
    chmod 700 "/home/$name"   # other lab users must not read each other's files
}

# Only salted SHA-512 hashes of the SSH passwords are stored here, never the
# passwords themselves. The passwords are weak ON PURPOSE and can be worked out
# from the OSINT materials - so the only way to "get" them is to play
# (OSINT -> wordlist -> hydra), or to crack the hash, which is the same job.

# ---- Accounts ----
create_user nassit '$6$q0yq$f.KE9fuKPfTAFHy.GhP/EfqOCdm6uhY9ljAJ7FSfI4krxIWZP/CI.V29pIYdjdeN5krUjpIf76qF5mfWhybOI1'
create_user mehdi  '$6$EmrJHPIZK$EzGBdORUCxMDq1uCBueeV746nHQV4IDltHb.EdzR5XghvNVzY7F7IJp7U4pz.XIY2TV2KJ5cvmbTT7uZQNoUw.'
create_user jannat '$6$VuqztR$Dif1dlVzmqjxh81qx7FDfsxkCwAY3JLgu7Lj.28zAWWsrYsFlDGQjhTg3y/HzFP3o09IsH3bSY.Qao3iGAJx1.'

# ---- Home folders (flavor + a couple of decoy files) ----
su - nassit -c 'mkdir -p ~/Pictures ~/Documents; touch ~/Pictures/family_photo.jpg ~/Pictures/graduation_1996.jpg ~/Pictures/barcelona_match.jpg; echo "Meeting with FSTBM alumni association next week." > ~/Documents/notes.txt'
su - mehdi  -c 'mkdir -p ~/Pictures ~/Documents; touch ~/Pictures/lilm_dog.jpg ~/Pictures/car_restoration_1.jpg ~/Pictures/car_restoration_2.jpg; echo "Structural mechanics course - review chapter 4." > ~/Documents/course_notes.txt'
su - jannat -c 'mkdir -p ~/Pictures ~/Documents; touch ~/Pictures/mimi_cat.jpg ~/Pictures/tetouan_beach.jpg ~/Pictures/tetouan_medina.jpg; echo "Print exam papers - deadline Friday." > ~/Documents/todo.txt'

echo "[*] Accounts created. Portal credentials are generated at start-up by plant-portal.sh."
