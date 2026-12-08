#!/usr/bin/env bash
# Variables de imagen permanentes para sesiones SSH del usuario vagrant.
source "${PROVISION_DIR:-/vagrant/provision}/lib.sh"

mkdir -p "$(dirname "$ENV_FILE")"
cat > "$ENV_FILE" <<EOV
DEBIAN_IMAGE=${DEBIAN_IMAGE_TAG}
OPENWRT_IMAGE=${OPENWRT_IMAGE_TAG}
SONIC_VS_IMAGE=${SONIC_VS_IMAGE_TAG}
EOV
chmod 644 "$ENV_FILE"

# 1) Shells de login e interactivas.
cat > /etc/profile.d/netlab-env.sh <<'EOP'
set -a; . /etc/netlab/images.env; set +a
EOP
# 2) Sesiones SSH sin shell de login (p. ej. `vagrant ssh -c`): pam_env.
sed -i '/^# BEGIN netlab/,/^# END netlab/d' /etc/environment
{ echo "# BEGIN netlab"; cat "$ENV_FILE"; echo "# END netlab"; } >> /etc/environment
# 1b) Terminales interactivas sin login (VS Code/Codespaces).
sed -i '/# BEGIN netlab/,/# END netlab/d' /etc/bash.bashrc
printf '# BEGIN netlab\n[ -r /etc/netlab/images.env ] && { set -a; . /etc/netlab/images.env; set +a; }\n# END netlab\n' >> /etc/bash.bashrc
# 3) sudo conserva las variables.
cat > /etc/sudoers.d/netlab-env <<'EOS'
Defaults env_keep += "DEBIAN_IMAGE OPENWRT_IMAGE SONIC_VS_IMAGE"
EOS
chmod 440 /etc/sudoers.d/netlab-env
visudo -cf /etc/sudoers.d/netlab-env >/dev/null || { rm -f /etc/sudoers.d/netlab-env; die "sudoers inválido"; }
log "OK"; sed 's/^/    /' "$ENV_FILE"
