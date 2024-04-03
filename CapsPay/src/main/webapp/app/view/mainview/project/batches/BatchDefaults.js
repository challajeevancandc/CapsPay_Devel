Ext.define('CapsPay.view.mainview.project.batches.BatchDefaults', {
    extend : 'Ext.window.Window',
    xtype : 'project-batchDefaults',
    title : 'Batch Defaults',
    requires : ['Ext.window.Window', 'CapsPay.view.mainview.project.batches.BatchesModel', 'CapsPay.view.mainview.project.batches.BatchesController','Ext.grid.plugin.CellEditing','CapsPay.model.project.BatchGrossDefaults'],
    controller : 'project-batches-viewctrl',
    viewModel : {
        type : 'project-batches-viewmodel'
    },
    layout : {
        type : 'border',
        align : 'stretch',
        pack : 'start'
    },
    width: 1100,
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
            maxWidth: 150,
            items: [{
                xtype: 'datefield',
                maxWidth: 110,
                fieldLabel: 'Start Date',
                reference: 'startDate',
            }, {
                xtype: 'datefield',
                maxWidth: 110,
                fieldLabel: 'End Date',
                reference: 'endDate',
                listeners: {
                    change: 'onEndDateChange'
                }
            }]
        }, {
            margin: '0 10 0 100',
            items: [{
                xtype: 'checkbox',
                align: 'left',
                lableWidth: 210,
                fieldLabel: 'Exclude Weekends',
                reference: 'isExcludeWeekends',
            },{
                xtype: 'checkbox',
                align: 'left',
                labelWidth: 210,
                fieldLabel: 'Combine to one line',
                reference: 'isCombinedToOneLine',
                handler: 'onCombineToOneLine'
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
                reference: 'batchdefaultsave',
                handler: 'onBatchDefaultsSave'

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
            }, {
                text: 'Copy down',
                xtype: 'button',
                reference: 'CopyDown',
                handler: 'onCopyDown'
            }, {
                text: 'Duplicate',
                xtype: 'button',
                color: 'blue',
                reference: 'Duplicate',
                handler: 'onDuplicate'

            }, {
                text: 'Add Pay Type',
                xtype: 'button',
                reference: 'addPayType',
                handler: 'onAddPayType'

            },{
                text: 'Remove Pay Type',
                xtype: 'button',
                reference: 'removePayType',
                handler: 'onRemovePayType'
            }]
        }]
    }, {
        region: 'center',
        xtype: 'grid',
        border: true,
        plugins : [{
            ptype : 'cellediting',
            clicksToEdit : 1,
            pluginId : 'cellediting'
        }],
        selModel : {
            selType : 'checkboxmodel'
        },
        reference : 'batchDefualtsFGrid',
        enableCellEditing: true,
        columnLines: true,
        scrollable: true,
        columns: [{
            text: 'Work Start Date',
            minWidth: 115,
            height: 70,
            dataIndex: 'workStartDate',
            editor: {
                xtype: 'datefield',
                format: 'D m/d/Y'
            }
        }, {
            text: 'Work End Date',
            minWidth: 115,
            dataIndex: 'workEndDate',
            editor: {
                xtype: 'datefield',
                format: 'D m/d/Y'
            }
        },  {
            text : 'Work Location',
            dataIndex : 'workLocation',
            height: 70,
            reference : 'workLocationCombo',
            // flex : 1,
            align : 'center',
            renderer : 'workLocationRenderer',
            editor : {
                xtype : 'combo',
                selectOnFocus : true,
                bind : {
                    store : '{workLocationList}'
                },
                listConfig : {
                    minWidth : 300
                },
                valueField : 'workLocation',
                displayField : 'workLocationDesc',
                queryMode : 'local'
            },
            width : 100
        }, {
            text : 'Payment Type',
            columns : [ {
                width: 160,
                reference: 'payUnits1',
                dataIndex: 'payUnits1',
                menuDisabled: true,
                allowBlank: true,
                editor: {
                    xtype : 'numberfield',
                    defaultValue : null,
                    allowBlank : true,
                    hideTrigger : true,
                },
                items:[{
                    xtype : 'fieldcontainer',
                    layout : 'hbox',
                    width : 130,
                    margin : '-25 10 0 20',
                    defaults : {
                        labelSeparator : ''
                    },
                    items : [{
                        xtype : 'textfield',
                        align: 'center',
                        width : 90,
                        emptyText : 'Enter Pay Type',
                        dataindex : 'payType',
                        reference : 'payTypeTxtField1',
                        listeners : {
                            specialkey : 'onEnterPayTypeDetailByPayType',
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
                        height : 23,
                        listeners : {
                            click : 'onFindPayTypeBtnClick'
                        }
                    }]
                },{
                    xtype : 'displayfield',
                    margin: '0 0 0 12',
                    align: 'center',
                    width : 100,
                    submitValue : false,
                    reference : 'payTypeDescription1',
                    name : 'payTypeDescription'
                },{
                    xtype: 'checkbox',
                    align: 'center',
                    width: 60,
                    margin: '-7 0 0 10',
                    fieldLabel: 'Amount',
                    dataindex: 'amt',
                    reference: 'amt',
                }]
            },{
                width: 160,
                reference: 'payUnits2',
                dataIndex: 'payUnits2',
                allowBlank: true,
                menuDisabled: true,
                editor: {
                    xtype : 'numberfield',
                    defaultValue: null,
                    allowBlank : true,
                    hideTrigger : true,
                },
                items:[{
                    xtype : 'fieldcontainer',
                    layout : 'hbox',
                    width : 130,
                    margin : '-25 10 0 20',
                    defaults : {
                        labelSeparator : ''
                    },
                    items : [{
                        xtype : 'textfield',
                        align: 'center',
                        width : 90,
                        emptyText: 'Enter Pay Type',
                        dataindex: 'payType',
                        reference : 'payTypeTxtField2',
                        name : 'payType',
                        listeners : {
                            specialkey : 'onEnterPayTypeDetailByPayType',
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
                        height : 23,
                        listeners : {
                            click : 'onFindPayTypeBtnClick'
                        }
                    }]
                },{
                    xtype : 'displayfield',
                    margin: '0 0 0 12',
                    align: 'center',
                    width : 100,
                    submitValue : false,
                    reference : 'payTypeDescription2',
                    name : 'payTypeDescription'
                },{
                    xtype: 'checkbox',
                    align: 'center',
                    width: 60,
                    margin: '-7 0 0 10',
                    fieldLabel: 'Amount',
                    dataindex: 'amt',
                    reference: 'amt',
                }]
            },{
                width: 160,
                reference: 'payUnits3',
                dataIndex: 'payUnits3',
                menuDisabled: true,
                allowBlank: true,
                editor: {
                    xtype : 'numberfield',
                    allowBlank : true,
                    hideTrigger : true,
                },
                items:[{
                    xtype : 'fieldcontainer',
                    layout : 'hbox',
                    width : 130,
                    margin : '-25 10 0 20',
                    defaults : {
                        labelSeparator : ''
                    },
                    items : [{
                        xtype : 'textfield',
                        align: 'center',
                        width : 90,
                        emptyText: 'Enter Pay Type',
                        dataindex: 'payType',
                        reference : 'payTypeTxtField3',
                        name : 'payType',
                        listeners : {
                            specialkey : 'onEnterPayTypeDetailByPayType',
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
                        height : 23,
                        listeners : {
                            click : 'onFindPayTypeBtnClick'
                        }
                    }]
                },{
                    xtype : 'displayfield',
                    margin: '0 0 0 12',
                    align: 'center',
                    width : 100,
                    submitValue : false,
                    reference : 'payTypeDescription3',
                    name : 'payTypeDescription'
                },{
                    xtype: 'checkbox',
                    align: 'center',
                    width: 60,
                    margin: '-7 0 0 10',
                    fieldLabel: 'Amount',
                    dataindex: 'amt',
                    reference: 'amt',
                }]
            },{
                width: 160,
                reference: 'payUnits4',
                allowBlank: true,
                dataIndex: 'payUnits4',
                menuDisabled: true,
                editor: {
                    xtype : 'numberfield',
                    allowBlank : true,
                    hideTrigger : true,
                },
                items:[{
                    xtype : 'fieldcontainer',
                    layout : 'hbox',
                    width : 130,
                    margin : '-25 10 0 20',
                    defaults : {
                        labelSeparator : ''
                    },
                    items : [{
                        xtype : 'textfield',
                        align: 'center',
                        width : 90,
                        emptyText: 'Enter Pay Type',
                        dataindex: 'payType',
                        reference : 'payTypeTxtField4',
                        name : 'payType',
                        listeners : {
                            specialkey : 'onEnterPayTypeDetailByPayType',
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
                        height : 23,
                        listeners : {
                            click : 'onFindPayTypeBtnClick'
                        }
                    }]
                },{
                    xtype : 'displayfield',
                    margin: '0 0 0 12',
                    align: 'left',
                    width : 100,
                    submitValue : false,
                    reference : 'payTypeDescription4',
                    name : 'payTypeDescription'
                },{
                    xtype: 'checkbox',
                    align: 'center',
                    width: 60,
                    margin: '-7 0 0 10',
                    fieldLabel: 'Amount',
                    dataindex: 'amt',
                    reference: 'amt',
                }]
            },{
                width: 160,
                reference: 'payUnits5',
                dataIndex: 'payUnits5',
                allowBlank: true,
                menuDisabled: true,
                editor: {
                    xtype : 'numberfield',
                    allowBlank : true,
                    hideTrigger : true,
                },
                items:[{
                    xtype : 'fieldcontainer',
                    layout : 'hbox',
                    width : 130,
                    margin : '-25 10 0 20',
                    defaults : {
                        labelSeparator : ''
                    },
                    items : [{
                        xtype : 'textfield',
                        align: 'center',
                        width : 90,
                        emptyText: 'Enter Pay Type',
                        dataindex: 'payType',
                        reference : 'payTypeTxtField5',
                        name : 'payType',
                        listeners : {
                            specialkey : 'onEnterPayTypeDetailByPayType',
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
                        height : 23,
                        listeners : {
                            click : 'onFindPayTypeBtnClick'
                        }
                    }]
                },{
                    xtype : 'displayfield',
                    margin: '0 0 0 12',
                    align: 'left',
                    width : 100,
                    submitValue : false,
                    reference : 'payTypeDescription5',
                    name : 'payTypeDescription'
                },{
                    xtype: 'checkbox',
                    align: 'center',
                    width: 60,
                    margin: '-7 0 0 10',
                    fieldLabel: 'Amount',
                    dataindex: 'amt',
                    reference: 'amt',
                }]
            },{
                width: 160,
                hidden: true,
                reference: 'payUnits6',
                dataIndex: 'payUnits6',
                menuDisabled: true,
                editor: {
                    xtype : 'numberfield',
                    allowBlank : true,
                    hideTrigger : true,
                },
                items:[{
                    xtype : 'fieldcontainer',
                    layout : 'hbox',
                    width : 130,
                    margin : '-25 10 0 20',
                    defaults : {
                        labelSeparator : ''
                    },
                    items : [{
                        xtype : 'textfield',
                        align: 'center',
                        width : 90,
                        emptyText: 'Enter Pay Type',
                        dataindex: 'payType',
                        reference : 'payTypeTxtField6',
                        name : 'payType',
                        listeners : {
                            specialkey : 'onEnterPayTypeDetailByPayType',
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
                        height : 23,
                        listeners : {
                            click : 'onFindPayTypeBtnClick'
                        }
                    }]
                },{
                    xtype : 'displayfield',
                    margin: '0 0 0 12',
                    align: 'left',
                    width : 100,
                    submitValue : false,
                    reference : 'payTypeDescription6',
                    name : 'payTypeDescription'
                },{
                    xtype: 'checkbox',
                    align: 'center',
                    width: 60,
                    margin: '-7 0 0 10',
                    fieldLabel: 'Amount',
                    dataindex: 'amt',
                    reference: 'amt',
                }]
            },{
                width: 160,
                hidden: true,
                reference: 'payUnits7',
                dataIndex: 'payUnits7',
                menuDisabled: true,
                editor: {
                    xtype : 'numberfield',
                    allowBlank : true,
                    hideTrigger : true,
                },
                items:[{
                    xtype : 'fieldcontainer',
                    layout : 'hbox',
                    width : 130,
                    margin : '-25 10 0 20',
                    defaults : {
                        labelSeparator : ''
                    },
                    items : [{
                        xtype : 'textfield',
                        align: 'center',
                        width : 90,
                        emptyText: 'Enter Pay Type',
                        dataindex: 'payType',
                        reference : 'payTypeTxtField7',
                        name : 'payType',
                        listeners : {
                            specialkey : 'onEnterPayTypeDetailByPayType',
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
                        height : 23,
                        listeners : {
                            click : 'onFindPayTypeBtnClick'
                        }
                    }]
                },{
                    xtype : 'displayfield',
                    margin: '0 0 0 12',
                    align: 'left',
                    width : 100,
                    submitValue : false,
                    reference : 'payTypeDescription7',
                    name : 'payTypeDescription'
                },{
                    xtype: 'checkbox',
                    align: 'center',
                    width: 60,
                    margin: '-7 0 0 10',
                    fieldLabel: 'Amount',
                    dataindex: 'amt',
                    reference: 'amt',
                }]
            },{
                width: 160,
                hidden: true,
                reference: 'payUnits8',
                dataIndex: 'payUnits8',
                menuDisabled: true,
                editor: {
                    xtype : 'numberfield',
                    allowBlank : true,
                    hideTrigger : true,
                },
                items:[{
                    xtype : 'fieldcontainer',
                    layout : 'hbox',
                    width : 130,
                    margin : '-25 10 0 20',
                    defaults : {
                        labelSeparator : ''
                    },
                    items : [{
                        xtype : 'textfield',
                        align: 'center',
                        width : 90,
                        emptyText: 'Enter Pay Type',
                        dataindex: 'payType',
                        reference : 'payTypeTxtField8',
                        name : 'payType',
                        listeners : {
                            specialkey : 'onEnterPayTypeDetailByPayType',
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
                        height : 23,
                        listeners : {
                            click : 'onFindPayTypeBtnClick'
                        }
                    }]
                },{
                    xtype : 'displayfield',
                    margin: '0 0 0 12',
                    align: 'left',
                    width : 100,
                    submitValue : false,
                    reference : 'payTypeDescription8',
                    name : 'payTypeDescription'
                },{
                    xtype: 'checkbox',
                    align: 'center',
                    width: 60,
                    margin: '-7 0 0 10',
                    fieldLabel: 'Amount',
                    dataindex: 'amt',
                    reference: 'amt',
                }]
            },{
                width: 160,
                hidden: true,
                reference: 'payUnits9',
                dataIndex: 'payUnits9',
                menuDisabled: true,
                editor: {
                    xtype : 'numberfield',
                    allowBlank : true,
                    hideTrigger : true,
                },
                items:[{
                    xtype : 'fieldcontainer',
                    layout : 'hbox',
                    width : 130,
                    margin : '-25 10 0 20',
                    defaults : {
                        labelSeparator : ''
                    },
                    items : [{
                        xtype : 'textfield',
                        align: 'center',
                        width : 90,
                        emptyText: 'Enter Pay Type',
                        dataindex: 'payType',
                        reference : 'payTypeTxtField9',
                        name : 'payType',
                        listeners : {
                            specialkey : 'onEnterPayTypeDetailByPayType',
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
                        height : 23,
                        listeners : {
                            click : 'onFindPayTypeBtnClick'
                        }
                    }]
                },{
                    xtype : 'displayfield',
                    margin: '0 0 0 12',
                    align: 'left',
                    width : 100,
                    submitValue : false,
                    reference : 'payTypeDescription9',
                    name : 'payTypeDescription'
                },{
                    xtype: 'checkbox',
                    align: 'center',
                    width: 60,
                    margin: '-7 0 0 10',
                    fieldLabel: 'Amount',
                    dataindex: 'amt',
                    reference: 'amt',
                }]
            },{
                width: 160,
                hidden: true,
                reference: 'payUnits10',
                dataIndex: 'payUnits10',
                menuDisabled: true,
                editor: {
                    xtype : 'numberfield',
                    allowBlank : true,
                    hideTrigger : true,
                },
                items:[{
                    xtype : 'fieldcontainer',
                    layout : 'hbox',
                    width : 130,
                    margin : '-25 10 0 20',
                    defaults : {
                        labelSeparator : ''
                    },
                    items : [{
                        xtype : 'textfield',
                        align: 'center',
                        width : 90,
                        emptyText: 'Enter Pay Type',
                        dataindex: 'payType',
                        reference : 'payTypeTxtField10',
                        name : 'payType',
                        listeners : {
                            specialkey : 'onEnterPayTypeDetailByPayType',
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
                        height : 23,
                        listeners : {
                            click : 'onFindPayTypeBtnClick'
                        }
                    }]
                },{
                    xtype : 'displayfield',
                    margin: '0 0 0 12',
                    align: 'left',
                    width : 100,
                    submitValue : false,
                    reference : 'payTypeDescription10',
                    name : 'payTypeDescription'
                },{
                    xtype: 'checkbox',
                    align: 'center',
                    width: 60,
                    margin: '-7 0 0 10',
                    fieldLabel: 'Amount',
                    dataindex: 'amt',
                    reference: 'amt',
                }]
            }]
        }],
        store: {
            fields: ['workStartDate', 'workEndDate', 'workLocation','payUnits1','payUnits2','payUnits3','payUnits4', 'payUnits5','payUnits6','payUnits7','payUnits8','payUnits9','payUnits10', 'amt'],
            data: []
           }
    }],
    listeners: {
        afterrender: 'onBatchDefaultsAfterRender'
    }
})