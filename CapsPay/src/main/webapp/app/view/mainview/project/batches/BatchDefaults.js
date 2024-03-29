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
    }, {
        region: 'center',
        xtype: 'grid',
        border: true,
        plugins : {
            ptype : 'cellediting',
            clicksToEdit : 1,
        },
        enableCellEditing: true,
        columnLines: true,
        scrollable: true,
        columns: [{
            text: 'Work Start Date',
            minWidth: 125,
            height: 70,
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
                valueField : 'locationId',
                displayField : 'locationName',
                queryMode : 'local'
            },
            width : 100
        }, {
            text : 'Payment Type',
            columns : [ {
                width: 160,
                dataIndex: 'payUnits1',
                menuDisabled: true,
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
                        width : 80,

                        emptyText : 'Pay Type',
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
                dataIndex: 'payUnits2',
                menuDisabled: true,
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
                        width : 80,
                        emptyText: 'Pay Type',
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
                dataIndex: 'payUnits3',
                menuDisabled: true,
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
                        width : 80,
                        emptyText: 'Pay Type',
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
                dataIndex: 'payUnits4',
                menuDisabled: true,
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
                        width : 80,
                        emptyText: 'Pay Type',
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
                    align: 'center',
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
            }]
        }],
        store: {
            fields: ['workStartDate', 'workEndDate', 'workLocation','payUnits1','payUnits2','payUnits3','payUnits4', 'payType', 'amt'],
            data: [
                {
                    workStartDate: '2023-11-01',
                    workEndDate: '2023-11-05',
                    workLocation: 'A',
                    payUnits1 : 1,
                    payUnits2 : 2,
                    payUnits3 : 3,
                    payUnits4 : 4,
                    payType: 'Type1',
                    amt: true
                },
                {
                    workStartDate: '2023-11-06',
                    workEndDate: '2023-11-10',
                    workLocation: 'B',
                    payUnits1 : 10,
                    payUnits2 : 20,
                    payUnits3 : 30,
                    payUnits4 : 40,
                    payRate: 'Rate2',
                    payType: 'Type2',
                    amt: false
                },
                {
                    workStartDate: '2023-11-11',
                    workEndDate: '2023-11-15',
                    workLocation: 'C',
                    payUnits1 : 100,
                    payUnits2 : 200,
                    payUnits3 : 300,
                    payUnits4 : 400,
                    payRate: 'Rate3',
                    payType: 'Type3',
                    amt: true
                },
                {
                    workStartDate: '2023-11-16',
                    workEndDate: '2023-11-20',
                    workLocation: 'D',
                    payUnits1 : 1000,
                    payUnits2 : 2000,
                    payUnits3 : 3000,
                    payUnits4 : 4000,
                    payRate: 'Rate4',
                    payType: 'Type4',
                    amt: false
                }
            ]
        }
    }]
})