Ext.define('CapsPay.view.mainview.project.batches.BatchDefaults', {
    extend : 'Ext.window.Window',
    xtype : 'project-batchDefaults',
    title : 'Batch Defaults',
    requires : ['Ext.window.Window', 'CapsPay.view.mainview.project.batches.BatchesModel', 'CapsPay.view.mainview.project.batches.BatchesController','CapsPay.view.common.CustomGrid','Ext.grid.plugin.CellEditing'],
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
            maxWidth: 300,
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
                align: 'left',
                lableWidth: 210,
                fieldLabel: 'Exclude Weekends',
                reference: 'excludeWeekends',
            },{
                xtype: 'checkbox',
                align: 'left',
                labelWidth: 210,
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
        xtype: 'grid',
        border: true,
        ptype: 'cellEditing',
        pluginId: 'cellEditing',
        enableCellEditing: true,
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
            text: 'PAY TYPE',
            width: 160,
            height: 80,
            align: 'center',
            reference: 'paytype',
            items:[{
                xtype : 'fieldcontainer',
                layout : 'hbox',
                width : 130,
                margin : '0 10 0 20',
                defaults : {
                    labelSeparator : ''
                },
                items : [{
                    xtype : 'textfield',
                    align: 'center',
                    width : 80,
                    reference : 'payTypeTxtField',
                    name : 'payType',
                    listeners : {
                        blur : 'getPayTypeDetailByPayType',
                        specialkey : 'onEnterPayTypeDetailByPayType',
                        change : 'onPayTypeValueChange'
                    }
                }, {
                    xtype : 'hiddenfield',
                    fieldLabel : 'Pay Type Id',
                    reference : 'payTypeIdTxtField',
                    name : 'payTypeId'
                }, {
                    xtype : 'button',
                    iconCls : 'magnifier-icon',
                    tooltip : 'Find PayType',
                    width : 25,
                    height : 22,
                    listeners : {
                        click : 'onFindPayTypeBtnClick'
                    }
                }]
            },{
                xtype: 'checkbox',
                align: 'center',
                margin: '5 0 0 0',
                fieldLabel: 'AMT',
                reference: 'amt',
            }]
        },{
            text: 'PAY TYPE',
            width: 160,
            height: 80,
            align: 'center',
            reference: 'paytype',
            items:[{
                xtype : 'fieldcontainer',
                layout : 'hbox',
                width : 130,
                margin : '0 10 0 20',
                defaults : {
                    labelSeparator : ''
                },
                items : [{
                    xtype : 'textfield',
                    align: 'center',
                    width : 80,
                    reference : 'payTypeTxtField',
                    name : 'payType',
                    listeners : {
                        blur : 'getPayTypeDetailByPayType',
                        specialkey : 'onEnterPayTypeDetailByPayType',
                        change : 'onPayTypeValueChange'
                    }
                }, {
                    xtype : 'hiddenfield',
                    fieldLabel : 'Pay Type Id',
                    reference : 'payTypeIdTxtField',
                    name : 'payTypeId'
                }, {
                    xtype : 'button',
                    iconCls : 'magnifier-icon',
                    tooltip : 'Find PayType',
                    width : 25,
                    height : 22,
                    listeners : {
                        click : 'onFindPayTypeBtnClick'
                    }
                }]
            },{
                xtype: 'checkbox',
                align: 'center',
                margin: '5 0 0 0',
                fieldLabel: 'AMT',
                reference: 'amt',
            }]
        },{
            text: 'PAY TYPE',
            width: 160,
            height: 80,
            align: 'center',
            reference: 'paytype',
            items:[{
                xtype : 'fieldcontainer',
                layout : 'hbox',
                width : 130,
                margin : '0 10 0 20',
                defaults : {
                    labelSeparator : ''
                },
                items : [{
                    xtype : 'textfield',
                    align: 'center',
                    width : 80,
                    reference : 'payTypeTxtField',
                    name : 'payType',
                    listeners : {
                        blur : 'getPayTypeDetailByPayType',
                        specialkey : 'onEnterPayTypeDetailByPayType',
                        change : 'onPayTypeValueChange'
                    }
                }, {
                    xtype : 'hiddenfield',
                    fieldLabel : 'Pay Type Id',
                    reference : 'payTypeIdTxtField',
                    name : 'payTypeId'
                }, {
                    xtype : 'button',
                    iconCls : 'magnifier-icon',
                    tooltip : 'Find PayType',
                    width : 25,
                    height : 22,
                    listeners : {
                        click : 'onFindPayTypeBtnClick'
                    }
                }]
            },{
                xtype: 'checkbox',
                align: 'center',
                margin: '5 0 0 0',
                fieldLabel: 'AMT',
                reference: 'amt',
            }]
        },{
            text: 'PAY TYPE',
            width: 160,
            height: 80,
            align: 'center',
            reference: 'paytype',
            items:[{
                xtype : 'fieldcontainer',
                layout : 'hbox',
                width : 130,
                margin : '0 10 0 20',
                defaults : {
                    labelSeparator : ''
                },
                items : [{
                    xtype : 'textfield',
                    align: 'center',
                    width : 80,
                    reference : 'payTypeTxtField',
                    name : 'payType',
                    listeners : {
                        blur : 'getPayTypeDetailByPayType',
                        specialkey : 'onEnterPayTypeDetailByPayType',
                        change : 'onPayTypeValueChange'
                    }
                }, {
                    xtype : 'hiddenfield',
                    fieldLabel : 'Pay Type Id',
                    reference : 'payTypeIdTxtField',
                    name : 'payTypeId'
                }, {
                    xtype : 'button',
                    iconCls : 'magnifier-icon',
                    tooltip : 'Find PayType',
                    width : 25,
                    height : 22,
                    listeners : {
                        click : 'onFindPayTypeBtnClick'
                    }
                }]
            },{
                xtype: 'checkbox',
                align: 'center',
                margin: '5 0 0 0',
                fieldLabel: 'AMT',
                reference: 'amt',
            }]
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