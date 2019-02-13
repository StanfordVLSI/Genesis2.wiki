;;; genesis2-mode.el --- multi-mode Perl embedded in Verilog

;;; Based on (or copied from :-) html-php.el by Dave Love
;; Copyright (C) 2008  Dave Love
;; Author: Dave Love <fx@gnu.org>
;; Keywords: languages
;; $Revision: 2$
;; URL: http://www.loveshack.ukfsn.org/emacs

;; This file is free software; you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation; either version 2, or (at your option)
;; any later version.

;; This file is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with GNU Emacs; see the file COPYING.  If not, write to
;; the Free Software Foundation, Inc., 59 Temple Place - Suite 330,
;; Boston, MA 02111-1307, USA.

;;; Commentary:

;; Multiple-mode editing of Perl embedded in Verilog.  Subject to the
;; limitations of multi-mode.el.

;;; Code:

(require 'multi-mode)
(require 'perl-mode)

;(setq cperl-invalid-face nil) ;; remove annoying end of line space markup from cperl
;(setq cperl-electric-keywords t) ;; expands for keywords such as foreach, while, etc...
;(setq cperl-hairy t) ;; Turns on most of the CPerlMode options



;; Main body
(defun genesis2-mode ()
  "Mode for editing Perl embedded in Verilog, using multi-mode."
  (interactive)
  (set (make-local-variable 'multi-mode-alist)
       '((verilog-mode)
	 (perl-mode . genesis2-mode-chunk-region)))
  (multi-mode-install-modes))

(defun genesis2-mode-chunk-region (pos)
  "Mode-selecting function for Perl embedded in Verilog.
See `multi-mode-alist'."
  (let ((case-fold-search t)
	pi-start pi-end next-pi)
    (save-excursion
      (save-restriction
	(widen)
	(goto-char pos)
	(save-excursion
	  (let* ((p1 (save-excursion
		       (re-search-backward "^" nil t)
		       ;; shacham: are we right before the perl marker?
		       (if (looking-at "[ \t]*//;")
			   (search-forward "//;" nil t))))
		 
		 (match-end (if p1 (match-end 0)))
		 
		 (p2 (unless p1
		       (save-excursion
			 ;; Check whether we're on the processing
			 ;; instruction start.  Skip definitely clear of
			 ;; it and then search backwards.
			 (goto-char (min (point-max) (+ (point) 3)))
			 (search-backward "//;" (- (point) 7) t))))

		 ;; Otherwise search backwards simply.
		 (p3 (unless (or p1 p2) (search-backward "//;" nil t)))
		 )
	    (if (or p2 p3) (setq match-end (match-end 0)))
	    (setq pi-start (or p1 p2 p3))
	    ;; shacham: start at begining of line
	    (if pi-start 
		(setq pi-start (re-search-backward "^" nil t)))
	    ;; Ready to search for matching terminator or next
	    ;; processing instruction.
	    (goto-char (or match-end pos))
	    ) ;; end of let*
	  (if pi-start
	      ;; Look forward for the PI terminator.
	      (let* ((p2 (search-forward "\n" nil t))
		     (p3 p2))
		;; shacham: optimization -- is the next line also perl?
		(if p3
		    (save-excursion
		      (while (looking-at "[ \t]*//;.*\n")
			(setq p3 (search-forward "\n" nil t)))))
		(setq pi-end (or p3 (point-max))))
	    (goto-char pos))
	  (if (and pi-start pi-end (< pos pi-end))
	      ;; We were between PI start and terminator.
	      (list 'perl-mode pi-start (- pi-end 1))
	    ;; Otherwise, look forward for a PI to delimit the Verilog region.
	    (setq next-pi (if (re-search-forward "\n[ \t]*//;" nil t)
			      (match-beginning 0)
			     (point-max)))
	    (if pi-start
		(list 'verilog-mode (or pi-end (point-min)) next-pi)
	      (list 'verilog-mode (point-min) next-pi)
	      ) ; end "if pi-start
	    ) ; end "if (and pi-s
	  )))))

(provide 'genesis2-mode)
;;; genesis2-mode.el ends here
