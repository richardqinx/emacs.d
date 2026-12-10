;;; init-po.el --- Gettext PO editing configuration -*- lexical-binding: t; -*-

;; Copyright (C) 2026 Richard Qin
;; SPDX-License-Identifier: GPL-3.0-or-later

;; Author: Richard Qin
;; This file is not part of GNU Emacs.

;;; Commentary:

;; Configure po-mode for editing GNU Gettext PO/POT translation files.
;; Enable soft line wrapping, automatic msgid insertion for new entries,
;; msgfmt validation, and msgcat-based line wrapping.

;;; Code:

;; ------------------------------------------------------------
;; Helpers
;; ------------------------------------------------------------

(defun my/po--run-msgcat (input)
  "Format PO string INPUT with msgcat and return (EXIT-CODE . OUTPUT)."
  (with-temp-buffer
    (insert input)
    (let* ((coding-system-for-write 'utf-8)
           (coding-system-for-read 'utf-8)
           (exit-code (call-process-region
                       (point-min) (point-max)
                       "msgcat" t t nil "-")))
      (cons exit-code (buffer-string)))))

(defun my/po--wrap-entry-msgstr (entry-text)
  "Format ENTRY-TEXT with msgcat and return its wrapped msgstr block."
  (let* ((header "msgid \"\"\nmsgstr \"Content-Type: text/plain; charset=UTF-8\\n\"\n\n")
         (result (my/po--run-msgcat (concat header entry-text))))
    (unless (= (car result) 0)
      (user-error "msgcat failed: %s" (string-trim (cdr result))))
    (with-temp-buffer
      (insert (cdr result))
      (goto-char (point-min))
      (unless (and (search-forward "\n\n" nil t)
                   (re-search-forward "^msgstr\\(\\[[0-9]+\\]\\)?[ \t]" nil t))
        (user-error "Failed to extract wrapped msgstr from msgcat output"))
      (buffer-substring-no-properties (match-beginning 0) (point-max)))))


;; ------------------------------------------------------------
;; Commands
;; ------------------------------------------------------------

(defun my/po-validate ()
  "Save the current PO buffer if modified and run `po-validate'."
  (interactive)
  (when (buffer-modified-p)
    (save-buffer))
  (po-validate))

(defun my/po-wrap-entry (&optional quiet)
  "Wrap the current PO entry's msgstr block using msgcat.
When QUIET is non-nil, skip non-applicable entries silently."
  (interactive)
  (cond
   ((not (executable-find "msgcat"))
    (unless quiet (user-error "msgcat is not installed")))
   ((bound-and-true-p po-read-only)
    (unless quiet (user-error "Buffer is read-only")))
   (t
    (po-find-span-of-entry)
    (if (or (eq po-entry-type 'obsolete)
            (string-empty-p (po-get-msgid)))
        (unless quiet
          (user-error "Cannot wrap header or obsolete entry"))
      (let* ((entry-text (buffer-substring-no-properties
                          po-start-of-msgctxt po-end-of-entry))
             (current-msgstr (buffer-substring-no-properties
                              po-start-of-msgstr-block po-end-of-entry))
             (wrapped-msgstr (my/po--wrap-entry-msgstr entry-text)))
        (unless (string-equal current-msgstr wrapped-msgstr)
          (let ((buffer-read-only po-read-only))
            (save-excursion
              (goto-char po-start-of-msgstr-block)
              (delete-region po-start-of-msgstr-block po-end-of-entry)
              (insert wrapped-msgstr)))
          (po-find-span-of-entry)
          (goto-char po-start-of-msgstr-form)))))))

(defun my/po-format-buffer ()
  "Wrap and format the entire PO buffer using msgcat."
  (interactive)
  (unless (executable-find "msgcat")
    (user-error "msgcat is not installed"))
  (when (bound-and-true-p po-read-only)
    (user-error "Buffer is read-only"))
  (let* ((orig-line (line-number-at-pos))
         (result (my/po--run-msgcat (buffer-string))))
    (unless (= (car result) 0)
      (user-error "msgcat failed: %s" (string-trim (cdr result))))
    (unless (string-equal (buffer-string) (cdr result))
      (let ((buffer-read-only po-read-only))
        (erase-buffer)
        (insert (cdr result)))
      (goto-char (point-min))
      (forward-line (1- orig-line))
      (po-find-span-of-entry)
      (po-current-entry))
    (message "Formatted PO buffer with msgcat")))

(defun my/po-subedit-exit-wrap (orig-fn &rest args)
  "Run ORIG-FN with ARGS and wrap the edited msgstr with msgcat."
  (let* ((marker (and (bound-and-true-p po-subedit-back-pointer)
                      (car po-subedit-back-pointer)))
         (editing-msgstr
          (and (markerp marker)
               (marker-buffer marker)
               (with-current-buffer (marker-buffer marker)
                 (save-excursion
                   (goto-char (marker-position marker))
                   (po-find-span-of-entry)
                   (= (marker-position marker)
                      po-start-of-msgstr-form))))))
    (apply orig-fn args)
    (when (and editing-msgstr (derived-mode-p 'po-mode))
      (my/po-wrap-entry t))))


;; ------------------------------------------------------------
;; PO Mode
;; ------------------------------------------------------------

(use-package po-mode
  ;; Installed via system package (elpa-po-mode).
  :ensure nil

  :mode
  ("\\.po[tx]?\\'\\|\\.po\\." . po-mode)

  :hook
  ((po-mode . visual-line-mode)
   (po-subedit-mode . visual-line-mode))

  :custom
  ;; Pre-fill empty msgstr with msgid when starting to edit.
  (po-auto-edit-with-msgid t)

  ;; Avoid leaving .mo files after running po-validate.
  (po-keep-mo-file nil)

  :bind
  (:map po-mode-map
        ("V"     . my/po-validate)
        ("C-c C-w" . my/po-wrap-entry)
        ("C-c C-f" . my/po-format-buffer))

  :config
  (advice-add 'po-subedit-exit :around #'my/po-subedit-exit-wrap))


(provide 'init-po)

;;; init-po.el ends here
