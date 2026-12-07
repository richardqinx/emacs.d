;;; early-init.el --- Early initialization -*- lexical-binding: t; -*-

;; Copyright (C) 2026 Richard Qin
;; SPDX-License-Identifier: GPL-3.0-or-later

;; Author: Richard Qin
;; This file is not part of GNU Emacs.

;;; Commentary:

;; Early initialization of Emacs.
;; Configure startup behavior before loading init.el.

;;; Code:

;; Disable automatic package initialization.
;; Package initialization is handled by init-packages.el.
(setq package-enable-at-startup nil)

;; Defer garbage collection during startup for faster initialization.
(setq gc-cons-threshold most-positive-fixnum
      gc-cons-percentage 0.6)

(add-hook 'emacs-startup-hook
          (lambda ()
            (setq gc-cons-threshold (* 16 1024 1024)
                  gc-cons-percentage 0.1)))

;; Avoid unnecessary frame resizing during startup.
(setq frame-inhibit-implied-resize t)

;; Disable unused GUI chrome before the initial frame is created.
(push '(tool-bar-lines . 0) default-frame-alist)
(push '(vertical-scroll-bars) default-frame-alist)

;;; early-init.el ends here
