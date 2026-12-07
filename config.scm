(use-modules (gnu)
             (gnu packages package-management)
             (guix channels)
             (nongnu packages linux)
             (nongnu packages nvidia)
             (nongnu system linux-initrd)
             (nonguix transformations))

(use-service-modules cups desktop networking ssh dbus)
(use-package-modules linux wm suckless fonts)

(define my-channels
  (append
   (list (channel
          (name 'nonguix)
          (url "https://gitlab.com/nonguix/nonguix")
          (introduction
           (make-channel-introduction
            "897c1a470da759236cc11798f4e0a5f7d4d59fbc"
            (openpgp-fingerprint
             "2A39 3FFF 68F4 EF7A 3D29  12AF 6F51 20A0 22FB B2D5"))))
         (channel
          (name 'guix-science)
          (url "https://codeberg.org/guix-science/guix-science")
          (branch "master")
          (introduction
           (make-channel-introduction
            "b1fe5aaff3ab48e798a4cce02f0212bc91f423dc"
            (openpgp-fingerprint
             "CA4F 8CF4 37D7 478F DA05  5FD4 4213 7701 1A37 8446"))))
         (channel
          (name 'cedb)
          (url "https://github.com/fredericboileau/guix-packages")
          (branch "main")
          (introduction
           (make-channel-introduction
            "02f5844dcc80b0a41409ba7da25c98024de63fd2"
            (openpgp-fingerprint
             "72C4 EEA7 98BA 6940 E6FC CD79 9825 C4EE C84D 24DC")))))
   %default-channels))

(define %my-os
  (operating-system
   (locale "en_CA.utf8")
   (timezone "America/Toronto")
   (keyboard-layout (keyboard-layout "us"))
   (host-name "cedguix")

   (kernel linux)
   (initrd microcode-initrd)
   (firmware (list linux-firmware))
   ;; The list of user accounts ('root' is implicit).
   (users (cons* (user-account
                  (name "ced")
                  (comment "Ced")
                  (group "users")
                  (home-directory "/home/ced")
                  (supplementary-groups '("wheel" "netdev" "audio" "video")))
                 %base-user-accounts))

   ;; Packages installed system-wide.  Users can also install packages
   ;; under their own account: use 'guix search KEYWORD' to search
   ;; for packages and 'guix install PACKAGE' to install a package.
   (packages
    (append (specifications->packages
             (list "git"
                   "fd"
                   "ripgrep"
                   "bat"
                   "fzf"
                   "curl"
                   "wget"
                   "starship"
                   "emacs"
                   "neovim"
                   "keychain"
                   "weechat"
                   "oils-for-unix"
                   "emacs-vterm"
                   "gnupg"
                   "pinentry-tty"

                   "swayfx"
                   "waybar"
                   "rofi"
                   "foot"
                   "alacritty"
                   "wl-clipboard"
                   "fontconfig"
                   "font-hack"
                   "librewolf"

                   "perl"
                   "make"
                   "cmake"
                   "gcc-toolchain"
                   "libtool"
                   "libvterm"
                   "node"

                   "claude-code"
                   "firefox"
                   "google-chrome-beta"
                   ))
            %base-packages))

   ;; Below is the list of system services.  To search for available
   ;; services, run 'guix system search KEYWORD' in a terminal.
   (services
    (append (list
             ;; To configure OpenSSH, pass an 'openssh-configuration'
             ;; record as a second argument to 'service' below.
             (service openssh-service-type)
             (service ntp-service-type)
             (service network-manager-service-type)
             (service wpa-supplicant-service-type)
             (service dbus-root-service-type)
             (service polkit-service-type)
             (service elogind-service-type))

            (modify-services
             %base-services
             (guix-service-type
              config =>
              (guix-configuration
               (inherit config)
               (channels my-channels)
                                        ;(guix (guix-for-channels my-channels))
               (substitute-urls
                (append (list "https://substitutes.nonguix.org"
                              "https://guix.bordeaux.inria.fr")
                        %default-substitute-urls))
               (authorized-keys
                (append
                 (list
                  (plain-file
                   "nonguix.pub"
                   "(public-key
                   (ecc
                    (curve Ed25519)
                    (q #C1FD53E5D4CE971933EC50C9F307AE2171A2D3B52C804642A7A35F84F3A4EA98#)))")
                  (plain-file
                   "guix-science.pub"
                   "(public-key
                    (ecc
                     (curve Ed25519)
                     (q #89FBA276A976A8DE2A69774771A92C8C879E0F24614AAAAE23119608707B3F06#)))"))
                 %default-authorized-guix-keys)))))))



   (bootloader (bootloader-configuration
                (bootloader grub-efi-bootloader)
                (targets (list "/boot/efi"))
                (keyboard-layout keyboard-layout)))
   (swap-devices (list (swap-space
                        (target (uuid
                                 "4105c3ca-a477-4336-b196-564912f095eb")))))

   ;; The list of file systems that get "mounted".  The unique
   ;; file system identifiers there ("UUIDs") can be obtained
   ;; by running 'blkid' in a terminal.
   (file-systems (cons* (file-system
                         (mount-point "/")
                         (device (uuid
                                  "0d53bcb2-eecf-428b-bdec-04d65144a85d"
                                  'btrfs))
                         (type "btrfs"))
                        (file-system
                         (mount-point "/boot/efi")
                         (device (uuid "285B-5030"
                                       'fat32))
                         (type "vfat")) %base-file-systems))))

((nonguix-transformation-nvidia
  #:driver nvda-580
  #:configure-xorg? #f)
 %my-os)
