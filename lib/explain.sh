#!/usr/bin/env bash
# lib/explain.sh: plain-English help for --explain

explain() {
    case "$1" in
        ssh) echo "SSH lets people log in remotely. Passwords can be guessed; keys are far harder. Undo: restore the old line in sshd_config and restart SSH." ;;
        firewall) echo "A firewall blocks connections you did not ask for. Undo: disable it (e.g. sudo ufw disable). Allow SSH first if you use it remotely." ;;
        ports) echo "A listening port is a door a program holds open. Close what you don't use. Undo: start the service again." ;;
        updates) echo "Updates often fix security holes. Undo: downgrade from your package cache, though this is rarely wise." ;;
        permissions) echo "If others can edit system files, they may gain control. Undo: chmod back to the old value shown in the warning." ;;
        accounts) echo "UID 0, empty passwords and NOPASSWD rules give easy power. Undo: sudo passwd -u USER, or restore the sudo rule with visudo." ;;
        kernel) echo "Kernel settings make attacks harder. Undo: delete your file in /etc/sysctl.d/ and reboot." ;;
        services) echo "Old services send data in plain text. Undo: sudo systemctl enable --now NAME." ;;
        encryption) echo "Encryption protects your files if the laptop is stolen while off. It is usually set up at install time. Back up first." ;;
        suid) echo "A SUID program runs as its owner, often root. One that no package owns deserves a look. Undo: sudo chmod u+s FILE." ;;
        keys) echo "A private SSH key is like a password file. Only you should read it. Undo: chmod to the old mode (not recommended)." ;;
        docker) echo "Anyone in the docker group can effectively become root. Undo: sudo usermod -aG docker USER." ;;
        home) echo "Other users may be able to read your files. Undo: chmod 755 on the folder." ;;
        *) echo "Topics: ssh firewall ports updates permissions accounts kernel services encryption suid keys docker home"; return 2 ;;
    esac
}
