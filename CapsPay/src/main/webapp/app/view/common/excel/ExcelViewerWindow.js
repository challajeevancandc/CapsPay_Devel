Ext.define('CapsPay.view.common.excel.ExcelViewerWindow', {
    extend: 'Ext.window.Window',
    alias: 'widget.excelviewer',

    requires: [
        'Ext.layout.container.Fit',
        'Ext.grid.Panel',
        'CapsPay.view.common.excel.ExcelViewerController',
        'CapsPay.view.common.excel.ExcelViewerModel'
    ],

    title: 'Excel Viewer (Read-Only)',
    modal: true,
    resizable: true,
    closable: true,
    maximizable: true,
    layout: 'fit',
    width: 900,
    height: 640,
    bodyPadding: 0,
    autoShow: true,

    controller: 'excelviewer',
    viewModel: 'excelviewer',

    config: {
        fileUrl: null
    },

    bind: {
        title: '{fileTitle}'
    },

    listeners: {
        afterrender: 'onAfterRender'
    },

    items: [{
        xtype: 'grid',
        reference: 'excelGrid',
        bind: { store: '{excelStore}' },
        columns: []
    }]
});