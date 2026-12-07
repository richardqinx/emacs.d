;;; init-mail.el --- Mail sending configuration -*- lexical-binding: t; -*-

;; Copyright (C) 2026 Richard Qin
;; SPDX-License-Identifier: GPL-3.0-or-later

;; Author: Richard Qin
;; This file is not part of GNU Emacs.

;;; Commentary:

;; Configure outgoing email using msmtp via sendmail and message-mode.
;; Envelope sender is derived from the From header so msmtp can select
;; the matching account from ~/.msmtprc.

;;; Code:

;; ------------------------------------------------------------
;; User identity
;; ------------------------------------------------------------

(setq user-full-name "Richard Qin"
      user-mail-address "richard.qin.x@gmail.com")


;; ------------------------------------------------------------
;; Sendmail / msmtp
;; ------------------------------------------------------------

(use-package sendmail
  :ensure nil
  :defer t

  :custom
  ;; Use sendmail interface for composing mail.
  (send-mail-function #'sendmail-send-it)

  ;; Pass the From header address as the envelope sender (-f).
  (mail-specify-envelope-from t)
  (mail-envelope-from 'header)

  :config
  (when-let* ((msmtp (executable-find "msmtp")))
    (setq sendmail-program msmtp)))


;; ------------------------------------------------------------
;; Message Mode
;; ------------------------------------------------------------

(use-package message
  :ensure nil
  :defer t

  :custom
  ;; Send mail via sendmail-program (msmtp).
  (message-send-mail-function #'message-send-mail-with-sendmail)

  ;; Derive envelope-from from the From header and pass -f to msmtp.
  (message-sendmail-envelope-from 'header)
  (message-sendmail-f-is-evil nil)

  ;; Close the message buffer after sending.
  (message-kill-buffer-on-exit t))


;; ------------------------------------------------------------
;; Keybindings
;; ------------------------------------------------------------

(define-key my/tools-map
            (kbd "m")
            #'compose-mail)


(provide 'init-mail)

;;; init-mail.el ends here
