Ext.define('CapsPay.view.common.excel.ExcelViewer', {
    singleton: true,

    /**
     * Opens the Excel Viewer in a new tab without exposing importFileReference in the URL.
     * Falls back to popup-blocker message if blocked.
     * @param {String} importFileReference
     * @returns {Boolean} true if opened; false if blocked
     */
    openExcelInNewTab: function (importFileReference) {
        // 1) Open an about:blank tab first (more reliable for setting window.name)
        var win = window.open('', '_blank');

        if (!win) {
            Ext.Msg.show({
                title: 'Pop-up Blocked',
                msg: 'Please disable the popup blocker to open the file.',
                buttons: Ext.Msg.OK,
                icon: Ext.Msg.ERROR,
                modal: true
            });
            return false;
        }

        // 2) Store payload in window.name (as JSON string)
        //    Keep the key generic in case you add more fields later.
        try {
            win.name = JSON.stringify({ importFileReference: importFileReference });
        } catch (e) {
            // If JSON fails for any reason, fall back to query-string (last resort)
            win.location = 'excel-viewer.html?file=' + encodeURIComponent(importFileReference);
            return true;
        }

        // 3) Navigate to the viewer page
        win.location = 'excel-viewer.html';
        return true;
    }
});