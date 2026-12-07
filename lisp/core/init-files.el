;;; init-files.el --- File management -*- lexical-binding: t; -*-

;; Copyright (C) 2026 Richard Qin
;; SPDX-License-Identifier: GPL-3.0-or-later

;; Author: Richard Qin
;; This file is not part of GNU Emacs.

;;; Commentary:

;; Configure file backups and automatic saving.
;; Store generated files under the var/ directory.

;;; Code:

;; ------------------------------------------------------------
;; Directories
;; ------------------------------------------------------------

(defvar my/backup-directory
  (expand-file-name "var/backups/" user-emacs-directory)
  "Directory for backup files.")

(defvar my/auto-save-directory
  (expand-file-name "var/auto-save/" user-emacs-directory)
  "Directory for auto-save files.")

(defvar my/auto-save-list-directory
  (expand-file-name "var/auto-save-list/" user-emacs-directory)
  "Directory for auto-save session records.")

(dolist (dir (list my/backup-directory
                   my/auto-save-directory
                   my/auto-save-list-directory))
  (make-directory dir t))


;; ------------------------------------------------------------
;; Backups
;; ------------------------------------------------------------

;; Enable backup files.
(setq make-backup-files t)

;; Store all backups in a dedicated directory.
(setq backup-directory-alist
      `(("." . ,my/backup-directory)))

;; Use numbered backups.
(setq version-control t)

;; Keep several versions of each file.
(setq kept-new-versions 10
      kept-old-versions 2
      delete-old-versions t)


;; ------------------------------------------------------------
;; Auto-save
;; ------------------------------------------------------------

;; Enable automatic saving.
(setq auto-save-default t)

;; Store auto-save files in a dedicated directory.
;; SHA-1 avoids excessively long generated filenames.
(setq auto-save-file-name-transforms
      `((".*" ,my/auto-save-directory sha1)))

;; Store auto-save session records separately.
(setq auto-save-list-file-prefix
      (expand-file-name
       ".saves-"
       my/auto-save-list-directory))


;; ------------------------------------------------------------
;; Network security
;; ------------------------------------------------------------

(setq nsm-settings-file
      (expand-file-name
       "var/network-security.data"
       user-emacs-directory))


;; ------------------------------------------------------------
;; Auto-revert
;; ------------------------------------------------------------

(use-package autorevert
  :ensure nil

  :custom
  ;; Also refresh Dired and other non-file buffers automatically.
  (global-auto-revert-non-file-buffers t)

  :init
  (global-auto-revert-mode 1))


;; ------------------------------------------------------------
;; Auto-insert
;; ------------------------------------------------------------

(defun my/auto-insert-template (template-file)
  "Insert TEMPLATE-FILE from `auto-insert-directory' and expand placeholders."
  (let* ((path (expand-file-name template-file auto-insert-directory))
         (filename (file-name-nondirectory (or buffer-file-name "")))
         (basename (file-name-base (or buffer-file-name "")))
         (year (format-time-string "%Y"))
         (author (or user-full-name "Richard Qin"))
         (guard (upcase (replace-regexp-in-string "[^A-Za-z0-9]" "_" filename)))
         (replacements `(("{{FILENAME}}" . ,filename)
                         ("{{BASENAME}}" . ,basename)
                         ("{{YEAR}}"     . ,year)
                         ("{{AUTHOR}}"   . ,author)
                         ("{{GUARD}}"    . ,guard))))
    (insert-file-contents path)
    (dolist (pair replacements)
      (goto-char (point-min))
      (while (search-forward (car pair) nil t)
        (replace-match (cdr pair) t t)))
    (goto-char (point-min))
    (when (search-forward "{{CURSOR}}" nil t)
      (replace-match "" t t))))

(use-package autoinsert
  :ensure nil

  :custom
  ;; Store file templates under templates/.
  (auto-insert-directory
   (expand-file-name "templates/" user-emacs-directory))

  ;; Ask before inserting a template into a new file.
  (auto-insert-query t)

  :init
  (auto-insert-mode 1)

  :config
  (define-auto-insert "\\.c\\'"   (lambda () (my/auto-insert-template "c.tpl")))
  (define-auto-insert "\\.cpp\\'" (lambda () (my/auto-insert-template "cpp.tpl")))
  (define-auto-insert "\\.cc\\'"  (lambda () (my/auto-insert-template "cpp.tpl")))
  (define-auto-insert "\\.cxx\\'" (lambda () (my/auto-insert-template "cpp.tpl")))
  (define-auto-insert "\\.h\\'"   (lambda () (my/auto-insert-template "h.tpl")))
  (define-auto-insert "\\.hpp\\'" (lambda () (my/auto-insert-template "h.tpl")))
  (define-auto-insert "\\.el\\'"  (lambda () (my/auto-insert-template "el.tpl")))
  (define-auto-insert "\\.py\\'"  (lambda () (my/auto-insert-template "py.tpl")))
  (define-auto-insert "\\.sh\\'"  (lambda () (my/auto-insert-template "sh.tpl")))
  (define-auto-insert "\\.v\\'"   (lambda () (my/auto-insert-template "v.tpl")))
  (define-auto-insert "\\.sv\\'"  (lambda () (my/auto-insert-template "v.tpl"))))


(provide 'init-files)

;;; init-files.el ends here
