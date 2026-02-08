# 1. Accéder au FortiGate
#------------------------
ssh admin@IP_DU_FORTIGATE

# 2. Configuration des interfaces réseau
#--------------------------------------
show system interface

config system interface
    edit "wan1"
        set ip 192.168.1.1 255.255.255.0
        set allowaccess ping https ssh
        set role wan
    next
end

config system interface
    edit "lan"
        set ip 10.0.0.1 255.255.255.0
        set allowaccess ping https ssh
        set role lan
    next
end

# 3. Route par défaut (Internet)
#-----------------------------
config router static
    edit 1
        set gateway 192.168.1.254
        set device "wan1"
    next
end

# 4. Configuration DNS
#--------------------
config system dns
    set primary 8.8.8.8
    set secondary 1.1.1.1
end

# 5. Activer le NAT
#------------------
config firewall policy
    edit 1
        set name "LAN_to_WAN"
        set srcintf "lan"
        set dstintf "wan1"
        set srcaddr "all"
        set dstaddr "all"
        set action accept
        set schedule "always"
        set service "ALL"
        set nat enable
    next
end

# 6. Créer des règles de pare-feu
# Bloquer Facebook
#---------------------------------
config firewall address
    edit "Facebook"
        set type fqdn
        set fqdn "facebook.com"
    next
end

config firewall policy
    edit 2
        set srcintf "lan"
        set dstintf "wan1"
        set srcaddr "all"
        set dstaddr "Facebook"
        set action deny
        set schedule "always"
        set service "ALL"
    next
end

# 7. Gestion des utilisateurs (local)
#------------------------------------
config user local
    edit "user1"
        set type password
        set passwd P@ssw0rd
    next
end

# 8. Activer l’authentification sur une règle
# -------------------------------------------
config firewall policy
    edit 3
        set srcintf "lan"
        set dstintf "wan1"
        set srcaddr "all"
        set dstaddr "all"
        set action accept
        set schedule "always"
        set service "ALL"
        set groups "user1"
    next
end

# 9. Activer IPS / Antivirus / Web Filter
#----------------------------------------
config firewall policy
    edit 1
        set utm-status enable
        set av-profile "default"
        set ips-sensor "default"
        set webfilter-profile "default"
    next
end

# 10. Logs & monitoring
#----------------------
execute log display

diagnose firewall iprope show 100

# 11. Sauvegarde de configuration
#--------------------------------
execute backup config flash backup.conf

execute backup config tftp backup.conf 192.168.1.100

# 12. Redémarrer le FortiGate
#----------------------------
execute reboot
