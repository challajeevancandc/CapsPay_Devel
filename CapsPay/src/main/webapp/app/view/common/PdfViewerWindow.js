Ext.define('CapsPay.view.common.PdfViewerWindow', {
    extend: 'Ext.window.Window',
    xtype: 'pdfviewerwindow',

    requires: ['Ext.layout.container.Fit'],
    title: 'PDF Viewer',
    modal: true,
    resizable: true,
    closable: true,
    maximizable: true,
    layout: 'fit',
    width: 900,
    height: 640,
    bodyPadding: 0,
    defaultListenerScope: true,

    config: {
        /**
         * @cfg {String} pdfUrl Absolute or relative URL of the PDF to render.
         */
        pdfUrl: null,

        /**
         * @cfg {Boolean} allowDownload Toggle Download button.
         */
        allowDownload: true,

        /**
         * @cfg {Boolean} allowPrint Toggle Print button.
         */
        allowPrint: true,

        /**
         * @cfg {String} titleFromUrlPrefix Optional: prefix to use when inferring title from URL.
         */
        titleFromUrlPrefix: 'PDF: '
    },

    tbar: [{
        text: 'Open',
        tooltip: 'Open in new tab',
        iconCls: 'x-fa fa-external-link',
        handler: 'onOpenExternal'
    }, {
        text: 'Download',
        itemId: 'btnDownload',
        iconCls: 'x-fa fa-download',
        handler: 'onDownload'
    }, {
        text: 'Print',
        itemId: 'btnPrint',
        iconCls: 'x-fa fa-print',
        handler: 'onPrint'
    }, '->', {
        xtype: 'tbtext',
        itemId: 'statusText',
        text: ''
    }],

    items: [{
        xtype: 'component',
        itemId: 'pdfFrame',
        autoEl: {
            tag: 'iframe',
            // NOTE: keep it read-only by using the browser viewer; no editing UI.
            src: 'about:blank',
            style: 'width:100%;height:100%;border:0;'
        }
    }],

    listeners: {
        afterrender: 'onAfterRender',
        beforedestroy: 'onBeforeDestroy'
    },

    // -------- lifecycle ----------------------------------------------------

    onAfterRender: function () {
        this.down('#btnDownload').setVisible(this.getAllowDownload());
        this.down('#btnPrint').setVisible(this.getAllowPrint());

        if (!this.titleWasCustomized && this.getPdfUrl()) {
            const inferred = this.inferFileName(this.getPdfUrl());
            if (inferred) this.setTitle(this.getTitleFromUrlPrefix() + inferred);
        }
        if (this.getPdfUrl()) this.loadPdf(this.getPdfUrl());
    },

    onBeforeDestroy: function () {
        const frameCmp = this.down('#pdfFrame');
        if (frameCmp && frameCmp.getEl()) {
            try { frameCmp.getEl().dom.src = 'about:blank'; } catch (e) {}
        }
    },

    // -------- public API ---------------------------------------------------

    /**
     * Convenience: set a URL and load.
     * @param {String} url
     */
    setPdf: function (url) {
        this.setPdfUrl(url);
        this.loadPdf(url);
        // Update title if not custom
        if (!this.titleWasCustomized) {
            const inferred = this.inferFileName(url);
            if (inferred) this.setTitle(this.getTitleFromUrlPrefix() + inferred);
        }
    },

    /**
     * One-liner to show a PDF.
     * @param {String} url
     * @param {Object} cfg Optional window config overrides.
     */
    statics: {
        showPdf: function (url, cfg) {
            Ext.create('MyApp.view.pdf.PdfViewerWindow', Ext.apply({
                pdfUrl: url
            }, cfg || {})).show();
        }
    },

    // Keep track if dev changes the title manually
    setTitle: function (t) {
        this.titleWasCustomized = true;
        this.callParent([t]);
    },

    // React if pdfUrl is changed via config/update
    updatePdfUrl: function (url) {
        if (this.rendered && url) this.loadPdf(url);
    },

    // -------- actions ------------------------------------------------------

    loadPdf: function (url) {
        const frameCmp = this.down('#pdfFrame');
        if (!frameCmp) return;

        if (!url) {
            this.updateStatus('No PDF URL provided.');
            return;
        }

        this.setLoading('Loading PDF…');
        this.updateStatus('');

        const iframe = frameCmp.getEl().dom;
        iframe.onload = Ext.Function.createBuffered(function () {
            if (!this.destroyed) {
                this.setLoading(false);
                this.updateStatus('');
            }
        }, 100, this);

        // Fallback: if server blocks embedding (X-Frame-Options/CSP), user will see blank
        Ext.defer(function () {
            if (!this.destroyed) this.setLoading(false);
        }, 8000, this);

        try {
            iframe.src = url;
        } catch (e) {
            this.setLoading(false);
            this.updateStatus('Failed to set PDF URL.');
        }
    },

    onOpenExternal: function () {
        const url = this.getPdfUrl();
        if (url) window.open(url, '_blank', 'noopener');
    },

    onDownload: function () {
        const url = this.getPdfUrl();
        if (!url) return;

        const a = document.createElement('a');
        a.href = url;
        a.download = this.inferFileName(url) || 'document.pdf';
        a.rel = 'noopener';
        a.target = '_blank';
        document.body.appendChild(a);
        a.click();
        document.body.removeChild(a);
    },

    onPrint: function () {
        const frame = this.down('#pdfFrame').getEl().dom;
        try {
            if (frame && frame.contentWindow && frame.contentWindow.print) {
                frame.contentWindow.print();
            } else {
                this.onOpenExternal(); // fallback
            }
        } catch (e) {
            this.onOpenExternal(); // cross-origin protection fallback
        }
    },

    // -------- helpers ------------------------------------------------------

    updateStatus: function (msg) {
        const t = this.down('#statusText');
        if (t) t.setText(Ext.String.htmlEncode(msg || ''));
    },

    inferFileName: function (url) {
        try {
            const clean = (url || '').split('#')[0].split('?')[0];
            const parts = clean.split('/');
            return parts[parts.length - 1] || null;
        } catch (e) {
            return null;
        }
    }
});