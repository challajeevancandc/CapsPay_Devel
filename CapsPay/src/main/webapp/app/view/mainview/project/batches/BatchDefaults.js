Ext.define('CapsPay.view.mainview.project.batches.BatchDefaults', {
    extend : 'Ext.window.Window',
    xtype : 'project-batchDefaults',
    title : 'Batch Defaults',
    requires : ['Ext.window.Window', 'CapsPay.view.mainview.project.batches.BatchesModel', 'CapsPay.view.mainview.project.batches.BatchesController', 'CapsPay.view.common.CustomGrid'],
    controller : 'project-batches-viewctrl',
    viewModel : {
        type : 'project-batches-viewmodel'
    },
    layout : {
        type : 'border',
        align : 'stretch',
        pack : 'start'
    },
    width: 1000,
    height: 500,
    layout: 'border',
    modal: true,
    items: [{
        region: 'north',
        xtype: 'form',
        layout: 'column',
        bodyPadding: 10,
        defaults: {
            xtype: 'container',
            layout: 'form',
            columnWidth: 0.5,
            padding: '0 10 0 0'
        },
        items: [{
            items: [{
                xtype: 'datefield',
                maxWidth: 210,
                fieldLabel: 'Start Date',
                reference: 'startDate',
            }, {
                xtype: 'datefield',
                maxWidth: 210,
                fieldLabel: 'End Date',
                reference: 'endDate',
            }]
        }, {
            items: [{
                xtype: 'checkbox',
                fieldLabel: 'Exclude Weekends',
                reference: 'excludeWeekends',
            },{
                xtype: 'checkbox',
                fieldLabel: 'Combine to one line',
                reference: 'combineToLine',
            }]
        }],
        dockedItems: [{
            xtype: 'toolbar',
            dock: 'bottom',
            items: [ {
                text: 'Clear',
                iconCls: 'trash-o-icon',
                reference: 'clear',
                handler: 'onClear'
            },{
                text: 'Save',
                iconCls: 'save-icon',
                reference: 'save',
                handler: 'onSave'

            }, {
                text: 'delete',
                iconCls: 'delete-icon',
                handler: 'onDelete',
                reference: 'delete'
            }, {
                text: 'Refresh',
                iconCls: 'refresh-icon',
                handler: 'onRefresh',
                reference: 'refresh'
            }]
        }]
    }, {
        region: 'center',
        xtype: 'customgrid',
        border: true,
        columnLines: true,
        scrollable: true,
        columns: [{
            text: 'Work Start Date',
            minWidth: 125,
            dataIndex: 'workStartDate',
            editor: {
                xtype: 'datefield',
                format: 'm/d/Y'
            }
        }, {
            text: 'Work End Date',
            dataIndex: 'workEndDate',
            editor: {
                xtype: 'datefield',
                format: 'm/d/Y'
            }
        }, {
            text : 'Work Location',
            dataIndex : 'workLocation',
            editor: {
                xtype: 'textfield'
            }

        },{
            text: 'Payment Types',
            minWidth : 300,
            overflow: 'scroller',
            columns: [{
                text: 'paytype',
                reference: 'paytype1',
                columns: [{
                    text: 'Amt',
                    editor: {
                        xtype: 'checkbox'
                    },
                }]
            }, {
                text: 'paytype',
                reference: 'paytype2',
                columns: [{
                    text: 'Amt',
                    editor: {
                        xtype: 'checkbox'
                    },
                }]
            }, {
                text: 'paytype',
                reference: 'paytype3',
                columns: [{
                    text: 'Amt',
                    editor: {
                        xtype: 'checkbox'
                    },
                }]
            },{
                text: 'paytype',
                reference: 'paytype4',
                columns: [{
                    text: 'Amt',
                    editor: {
                        xtype: 'checkbox'
                    },
                }]
            },{
                text: 'paytype',
                reference: 'paytype5',
                columns: [{
                    text: 'Amt',
                    editor: {
                        xtype: 'checkbox'
                    },
                }]
            },{
                text: 'paytype',
                hidden: true,
                reference: 'paytype6',
                columns: [{
                    text: 'Amt',
                    editor: {
                        xtype: 'checkbox'
                    },
                }]
            },{
                text: 'paytype',
                hidden: true,
                reference: 'paytype7',
                columns: [{
                    text: 'Amt',
                    editor: {
                        xtype: 'checkbox'
                    },
                }]
            },{
                text: 'paytype',
                hidden: true,
                reference: 'paytype8',
                columns: [{
                    text: 'Amt',
                    editor: {
                        xtype: 'checkbox'
                    },
                }]
            },{
                text: 'paytype',
                hidden: true,
                reference: 'paytype9',
                columns: [{
                    text: 'Amt',
                    editor: {
                        xtype: 'checkbox'
                    },
                }]
            },{
                text: 'paytype',
                hidden: true,
                reference: 'paytype10',
                columns: [{
                    text: 'Amt',
                    editor: {
                        xtype: 'checkbox'
                    },
                }]
            },]
        }],
        dockedItems: [{
            xtype: 'toolbar',
            dock: 'bottom',
            items: [{
                text: 'Save',
                xtype: 'button',
                iconCls :  'save-icon color-blue small-btn-font-size',
                reference: 'gridSave',
                handler: 'onGridSave'
            }, {
                text: 'clear',
                xtype: 'button',
                color: 'blue',
                reference: 'gridClear',
                handler: 'onGridClear'
            }, {
                text: 'delete',
                xtype: 'button',
                iconCls: 'delete-icon color-blue small-btn-font-size',
                reference: 'gridDelete',
                handler: 'onGridDelete'
            }, {
                text: 'Copy down',
                xtype: 'button',
                color: 'blue',
                iconCls: 'copy-icon color-blue small-btn-font-size',
                reference: 'CopyDown',
                handler: 'onCopyDown'
            }, {
                text: 'Duplicate',
                xtype: 'button',
                color: 'blue',
                iconCls: 'duplicate-icon color-blue small-btn-font-size',
                reference: 'Duplicate',
                handler: 'onDuplicate'

            }, {
                text: 'Add Pay Type',
                xtype: 'button',
                iconCls: 'add-icon color-blue small-btn-font-size',
                reference: 'addPayType',
                handler: 'onAddPayType'

            }]
        }]
    }]
})