Ext.define('CapsPay.view.common.excel.ExcelViewerRoute', {
    extend: 'Ext.app.Controller',
    requires: ['CapsPay.view.common.excel.ExcelViewerWindow'], // xtype: 'excelviewer'

    routes: {
        'excel-viewer': 'showViewer',
        'excel-viewer?:params': 'showViewer' // allow query string
    },

    showViewer: function (params) {
        // read ?fileUrl=... from the hash query string
        var qs = (typeof params === 'string') ? params : '';
        var parsed = Ext.Object.fromQueryString(qs);
        var fileUrl = parsed.fileUrl || '';

        if (!fileUrl) {
            Ext.Msg.alert('Error', 'No file URL provided.');
            return;
        }

        // full-page viewport hosting your existing panel
        Ext.create('Ext.container.Viewport', {
            layout: 'fit',
            items: [{
                xtype: 'excelviewer',
                fileUrl: fileUrl
            }]
        });
    }
});