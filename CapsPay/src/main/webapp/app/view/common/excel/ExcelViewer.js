Ext.define('CapsPay.view.common.excel.ExcelViewer', {
    singleton: true,

    /**
     * Opens the Excel Viewer in a new tab. If a pop-up blocker prevents it,
     * shows an error modal.
     * @param {String} fileUrl
     * @returns {Boolean} true if opened; false if blocked
     */
    openExcelInNewTab: function (fileUrl) {
        var viewerUrl = Ext.String.format(
            'excel-viewer.html?file={0}',
            encodeURIComponent(fileUrl)
        );

        var win = window.open(viewerUrl, '_blank', 'noopener,noreferrer');

        // Synchronous detection (common case)
        var blocked = !win || win.closed || typeof win.closed === 'undefined';

        if (blocked) {
            Ext.Msg.show({
                title: 'Pop-up Blocked',
                msg: 'Please disable the Popup blocker to open the file.TC1',
                buttons: Ext.Msg.OK,
                icon: Ext.Msg.ERROR,
                modal: true
            });
            return false;
        }

        // Defensive: some browsers create then immediately close blocked windows — double-check shortly after.
        setTimeout(function () {
            try {
                if (!win || win.closed) {
                    Ext.Msg.show({
                        title: 'Pop-up Blocked',
                        msg: 'Please disable the Popup blocker to open the file.TC2',
                        buttons: Ext.Msg.OK,
                        icon: Ext.Msg.ERROR,
                        modal: true
                    });
                } else {
                    try { win.focus(); } catch (e) { /* no-op */ }
                }
            } catch (e) {
                // Accessing win may throw in odd cases; treat as blocked and notify.
                Ext.Msg.show({
                    title: 'Pop-up Blocked',
                    msg: 'Please disable the Popup blocker to open the file.TC3',
                    buttons: Ext.Msg.OK,
                    icon: Ext.Msg.ERROR,
                    modal: true
                });
            }
        }, 150);

        return true;
    }
});