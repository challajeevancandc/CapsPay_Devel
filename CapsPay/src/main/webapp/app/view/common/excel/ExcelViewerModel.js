Ext.define('CapsPay.view.common.excel.ExcelViewerModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.excelviewer',

    requires: [
        'Ext.data.Store'
    ],

    data: {
        fileTitle: 'Excel Viewer (Read-Only)'
    },

    stores: {
        excelStore: {
            type: 'store',
            fields: [],
            data: [],
            autoDestroy: true,
            proxy: {
                type: 'memory'
            }
        }
    }
});