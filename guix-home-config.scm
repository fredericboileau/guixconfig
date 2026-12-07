;; This is a sample Guix Home configuration which can help setup your
;; home directory in the same declarative manner as Guix System.
;; For more information, see the Home Configuration section of the manual.
(define-module (guix-home-config)
  #:use-module (gnu packages)
  #:use-module (gnu home)
  #:use-module (gnu home services)
  #:use-module (gnu home services shells)
  #:use-module (gnu home services desktop)
  #:use-module (gnu home services sound)
  #:use-module (gnu home services gnupg)
  #:use-module (gnu packages gnupg)
  #:use-module (gnu services)
  #:use-module (gnu system shadow)
  #:use-module (guix gexp)
  )

(define home-config
  (home-environment
   (packages (specifications->packages
              '("fish" "zsh" "starship" "fzf")))
   (services
    (append
     (list
	  (service home-dbus-service-type)
	  (service home-pipewire-service-type)
      (service home-gpg-agent-service-type
               (home-gpg-agent-configuration
                (pinentry-program
                 (file-append pinentry-tty "/bin/pinentry-tty"))
                (default-cache-ttl 28800)
                (max-cache-ttl 86400)))

      (service home-zsh-service-type
               (home-zsh-configuration
                (zshrc (list (local-file "zshrc")))))
      (service home-fish-service-type
               (home-fish-configuration
                (config (list (local-file "config.fish")))))
      (simple-service 'starship-config home-xdg-configuration-files-service-type
                      `(("starship.toml" ,(local-file "starship.toml"))))

      (simple-service 'guile-init home-files-service-type
                      `((".guile" ,(local-file "guile-init.scm")))))
     %base-home-services))))

home-config
