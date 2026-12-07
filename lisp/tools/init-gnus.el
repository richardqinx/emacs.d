;;; init-gnus.el --- Newsgroup reader configuration -*- lexical-binding: t; -*-

;; Copyright (C) 2026 Richard Qin
;; SPDX-License-Identifier: GPL-3.0-or-later

;; Author: Richard Qin
;; This file is not part of GNU Emacs.

;;; Commentary:

;; Configure Gnus for reading NNTP newsgroups (such as Gmane).
;; Store Gnus state, cache, and startup files under the var/ directory.

;;; Code:

;; ------------------------------------------------------------
;; Directories
;; ------------------------------------------------------------

(defvar my/gnus-directory
  (expand-file-name "var/gnus/" user-emacs-directory)
  "Directory for Gnus runtime data.")

(make-directory my/gnus-directory t)


;; ------------------------------------------------------------
;; Gnus
;; ------------------------------------------------------------

(use-package gnus
  :ensure nil

  :commands
  (gnus)

  :custom
  ;; Keep all Gnus files under var/gnus/.
  (gnus-home-directory my/gnus-directory)
  (gnus-directory (expand-file-name "news/" my/gnus-directory))
  (gnus-cache-directory (expand-file-name "cache/" my/gnus-directory))
  (gnus-startup-file (expand-file-name "newsrc" my/gnus-directory))
  (gnus-init-file (expand-file-name "gnus.el" my/gnus-directory))
  (message-directory (expand-file-name "mail/" my/gnus-directory))

  ;; Use only .newsrc.eld instead of the legacy .newsrc file.
  (gnus-save-newsrc-file nil)
  (gnus-read-newsrc-file nil)

  ;; Primary method is empty; configure NNTP servers as secondary.
  (gnus-select-method '(nnnil ""))
  (gnus-secondary-select-methods
   '((nntp "news.gmane.io")))

  ;; Sort threads by most recent activity.
  (gnus-thread-sort-functions
   '(gnus-thread-sort-by-most-recent-date))

  ;; Enable asynchronous article fetching.
  (gnus-asynchronous t))


;; ------------------------------------------------------------
;; Keybindings
;; ------------------------------------------------------------

(define-key my/tools-map
            (kbd "g")
            #'gnus)


(provide 'init-gnus)

;;; init-gnus.el ends here
