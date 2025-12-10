Ext.define('CapsPay.view.common.excel.ExcelViewerWindow', {
    extend: 'Ext.panel.Panel',
    alias:  'widget.excelviewer',
    requires: [
        'Ext.tab.Panel',
        'CapsPay.view.common.excel.ExcelViewerController',
        'CapsPay.view.common.excel.ExcelViewerModel'
    ],

    controller: 'excelviewer',
    viewModel:  'excelviewer',
    layout: 'fit',

    config: { fileUrl: null },

    listeners: {
        afterrender: 'onAfterRender'
    },

    items: [{
        xtype: 'tabpanel',
        reference: 'sheetsTabPanel',
        items: []
    }]
});