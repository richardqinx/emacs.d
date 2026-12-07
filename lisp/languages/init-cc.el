;;; init-cc.el --- C and C++ language configuration -*- lexical-binding: t; -*-

;; Copyright (C) 2026 Richard Qin
;; SPDX-License-Identifier: GPL-3.0-or-later

;; Author: Richard Qin
;; This file is not part of GNU Emacs.

;;; Commentary:

;; Configure C and C++ language editing.
;; Support traditional CC Mode and Tree-sitter modes.
;; Enable clangd integration through Eglot.

;;; Code:

;; ------------------------------------------------------------
;; C / C++ editing
;; ------------------------------------------------------------

(defun my/cc-mode-setup ()
  "Configure C and C++ editing in the current buffer."
  (setq-local indent-tabs-mode nil)

  ;; Start Eglot when clangd is available.
  (when (executable-find "clangd")
    (eglot-ensure)))


;; ------------------------------------------------------------
;; Major mode hooks
;; ------------------------------------------------------------

(dolist (hook '(c-mode-hook
                c-ts-mode-hook
                c++-mode-hook
                c++-ts-mode-hook))
  (add-hook hook #'my/cc-mode-setup))


(provide 'init-cc)

;;; init-cc.el ends here
