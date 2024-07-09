Ext.define('CapsPay.view.mainview.project.batches.BatchDefaults', {
    extend : 'Ext.window.Window',
    xtype : 'project-batchDefaults',
    title : 'Batch Defaults',
    requires : ['Ext.window.Window', 'CapsPay.view.mainview.project.batches.BatchesModel', 'CapsPay.view.mainview.project.batches.BatchDefaultsController','Ext.grid.plugin.CellEditing'],
    controller : 'project-batchdefaults-viewctrl',
    viewModel : {
        type : 'project-batches-viewmodel'
    },
    region : 'center',
    align : 'center',
    layout : {
        type : 'border',
        align : 'stretch',
        pack : 'start'
    },
    autoShow : true,
    width: 1188,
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
                allowBlank: false,
                fieldLabel: 'Start Date',
                reference: 'startDate',
                listeners: {
                    select: 'onEndDateChange',
                    blur : 'onEndDateChange',
                    specialkey: 'onEndDateSpecialKey'
                }
            }, {
                xtype: 'datefield',
                maxWidth: 110,
                allowBlank: false,
                fieldLabel: 'End Date',
                reference: 'endDate',
                listeners: {
                    select: 'onEndDateChange',
                    blur : 'onEndDateChange',
                    specialkey: 'onEndDateSpecialKey'

                }
            }]
        }, {
            margin: '0 10 0 100',
            maxWidth : 150,
            items: [{
                xtype: 'checkbox',
                align: 'left',
                lableWidth: 210,
                fieldLabel: 'Exclude weekends',
                reference: 'isExcludeWeekends',
                handler: 'onExcludeWeekends'
            },{
                xtype: 'checkbox',
                align: 'left',
                labelWidth: 210,
                fieldLabel: 'Combine to one line',
                reference: 'isCombinedToOneLine',
                handler: 'onCombineToOneLine'
            }]
        },{
            xtype : 'container',
            layout : 'hbox',
            maxWidth: 700,
            width: 700,
            height: 20,
            margin: '5 0 0 200',
            items: [{
                xtype : 'displayfield',
                fieldLabel : 'Last updated By',
                labelWidth : 100
            }, {
                xtype : 'displayfield',
                name : 'lastUpdatedBy',
                reference: 'lastUpdatedBy'

            }, {
                xtype : 'displayfield',
                labelSeparator : '',
                margin : '0 0 0 10',
                labelWidth : 15,
                fieldLabel : ' @'
            }, {
                xtype : 'displayfield',
                margin : '0 0 0 10',
                maxWidth: 300,
                name : 'updateDatetime',
                reference: 'updateDatetime'
            }]
        }],
        dockedItems: [{
            xtype: 'toolbar',
            dock: 'bottom',
            items: [{
                text: '<u>C</u>lear',
                tooltip: 'Alt + Backspace',
                iconCls: 'x-fa fa-close',
                reference: 'clear',
                handler: 'onClear'
            },{
                text: '<u>S</u>ave',
                tooltip: 'Alt + S',
                iconCls: 'save-icon',
                reference: 'batchdefaultsave',
                handler: 'onBatchDefaultsSave'
            }, {
                text: '<u>D</u>elete',
                tooltip: 'Ctrl + Backspace',
                iconCls: 'delete-icon',
                handler: 'onDelete',
                reference: 'delete'
            }, {
                text: '<u>R</u>efresh',
                tooltip: 'Alt + R',
                iconCls: 'refresh-icon',
                handler: 'onRefresh',
                reference: 'refresh'
            }, {
                text: '<u>C</u>opy Down',
                tooltip: 'ALt + C',
                xtype: 'button',
                reference: 'CopyDown',
                handler: 'onCopyDown'
            }, {
                text: '<u>D</u>uplicate',
                tooltip: 'Alt + D',
                xtype: 'button',
                color: 'blue',
                reference: 'Duplicate',
                handler: 'onDuplicate'
            }, {
                text: '+ Add <u>P</u>ay Type',
                tooltip: 'Alt + P',
                xtype: 'button',
                reference: 'addPayType',
                handler: 'onAddPayType'
            },{
                text: '- Remove <u>P</u>ay Type',
                tooltip: 'Ctrl + Alt + P',
                xtype: 'button',
                reference: 'removePayType',
                handler: 'onRemovePayType'
            },{
                text: '+ Add Ro<u>W</u>',
                tooltip: 'Alt + W',
                xtype: 'button',
                reference: 'addRow',
                handler: 'onAddRow'
            },{
                text: '- Remove Ro<u>W</u>',
                tooltip: 'Ctrl + Alt + W',
                xtype: 'button',
                reference: 'removeRow',
                handler: 'onRemoveRow'
            }]
        }]
    }, {
        region: 'center',
        xtype: 'grid',
        border: true,
        sortableColumns: false,
        bind : {
            store : '{gridrecordlist}'
        },
        plugins : [{
            ptype : 'cellediting',
            clicksToEdit : 1,
            pluginId : 'cellediting',
        }],
        selModel : {
            selType : 'checkboxmodel',
            listeners: {
                selectionchange: 'onBatchDefaultsCheckBoxSelect'
            }
        },
        reference : 'batchDefualtsFGrid',
        enableCellEditing: true,
        columnLines: true,
        autoScroll: true,
        columns: [{
            text: 'Work Start Date',
            minWidth: 115,
            height: 70,
            menuDisabled: true,
            dataIndex: 'workStartDate',
            allowBlank: false,
            format: 'm/d/Y',
            inputFormat: 'm/d/Y',
            reference: 'gridWorkStartDate',
            renderer: function (value, metaData, record) {
                return record.get('workStartDate') != "" ? Ext.Date.format(new Date(record.get('workStartDate')), 'D m/d/Y') : '';
            },
            editor: {
                xtype: 'datefield',
                showToday: false,
                format: 'm/d/Y',
                inputFormat: 'm/d/Y',
                allowBlank: false,
                listeners: {
                    // change: function (field, newValue, oldValue) {
                    //     var grid = field.up('grid');
                    //     var rowId = grid.getNavigationModel().recordIndex != null ? grid.getNavigationModel().recordIndex : grid.getNavigationModel().actionPosition.rowIdx;
                    //     var record = grid.getStore().getData().getAt(rowId);
                    //     if (record) {
                    //         var date = newValue != null ? Ext.Date.format(new Date(newValue), 'm/d/Y') : oldValue != null ? Ext.Date.format(new Date(oldValue), 'm/d/Y') : null;
                    //         record.set(field.name, date);
                    //     }
                    // },
                    select: function (field, newValue, oldValue) {
                        var grid = field.up('grid');
                        var rowId = grid.getNavigationModel().actionPosition.rowIdx;
                        var record = grid.getStore().getData().getAt(rowId);
                        if (record) {
                            var date = newValue != null ? Ext.Date.format(new Date(newValue), 'm/d/Y') : oldValue != null ? Ext.Date.format(new Date(oldValue), 'm/d/Y') : null;
                            record.set(field.name, date);
                        }
                    },
                    blur: 'onStartDateBlur',
                }
            }
        }, {
            text: 'Work End Date',
            minWidth: 115,
            height: 70,
            menuDisabled: true,
            dataIndex: 'workEndDate',
            allowBlank : false,
            format: 'D m/d/y',
            inputFormat: 'm/d/y',
            reference: 'gridWorkEndDate',
            renderer: function (value, metaData, record) {
                if(record.get('workEndDate') != ""){
                    return Ext.Date.format(new Date(record.get('workEndDate')), 'D m/d/Y');
                }else{
                    return '';
                }
              //  return record.get('workEndDate') != "" ? Ext.Date.format(new Date(record.get('workEndDate')), 'D m/d/Y') : '';
            },
            editor: {
                xtype: 'datefield',
                format: 'D m/d/y',
                inputFormat: 'm/d/Y',
                showToday : false,
                allowBlank: false,
                listeners: {
                    // change: function (field, newValue, oldValue) {
                    //     var grid = field.up('grid');
                    //     var rowId = grid.getNavigationModel().recordIndex != null ? grid.getNavigationModel().recordIndex :  grid.getNavigationModel().actionPosition.rowIdx;
                    //     var record =  grid.getStore().getData().getAt(rowId);
                    //     if (record) {
                    //         var date = newValue != null ? Ext.Date.format(new Date(newValue), 'D m/d/Y') : oldValue != null ? Ext.Date.format(new Date(oldValue), 'D m/d/Y') : null;
                    //         record.set(field.name, date);
                    //     }
                    // },
                    select: function (field, newValue, oldValue) {
                        var grid = field.up('grid');
                        var rowId = grid.getNavigationModel().actionPosition.rowIdx;
                        var record =  grid.getStore().getData().getAt(rowId);
                        if (record) {
                            var date = newValue != null ? Ext.Date.format(new Date(newValue), 'D m/d/Y') : oldValue != null ? Ext.Date.format(new Date(oldValue), 'D m/d/Y') : null;
                            record.set(field.name, date);
                        }
                    },
                    blur: function (field, newValue, oldValue) {
                        if(field.getValue() != null){
                            field.setValue(Ext.Date.format(new Date(field.getValue()), 'm/d/Y'));
                            var grid = field.up('grid');
                            var rowId = grid.getNavigationModel().actionPosition.rowIdx;
                            var record = grid.getStore().getData().getAt(rowId);
                            if (record) {
                                record.set('workEndDate',  Ext.Date.format(new Date(field.getValue()), 'D m/d/Y'));
                            }
                        }
                    }
                }
            }
        },{
            text: 'Work Location',
            reference: 'workLocationCombo',
            align: 'center',
            minWidth: 115,
            emptyText: 'Select Location',
            menuDisabled: true,
            forceSelection : true,
            allowBlank: true,
            queryMode: 'local',
            name: 'workLocationCombo',
            reference: 'workLocation',
            renderer: function (value, metaData, record) {
                return record.get('locationCode');
            },
            editor: {
                emptyText: 'Select Location',
                xtype: 'combo',
                allowBlank: true,
                selectOnFocus: true,
                bind: {
                    store: '{projectLocationList}'
                },
                listConfig: {
                    minWidth: 300
                },
                valueField: 'projectLocationId',
                displayField: 'locationCode',
                queryMode: 'local',
                listeners: {
                    select: function (field, record) {
                        var grid = field.up('grid');
                        var rowId = grid.getNavigationModel().recordIndex != null ? grid.getNavigationModel().recordIndex :  grid.getNavigationModel().actionPosition.rowIdx;
                        var selectedRecod =  grid.getStore().getData().getAt(rowId);
                        selectedRecod.set('locationCode', record.data.locationCode);
                        selectedRecod.set('projectLocationId', record.data.projectLocationId);
                    },
                    blur: function (field, newValue, oldValue) {
                        if (field.getValue() != null) {
                            field.setValue(field.getRawValue());
                        }
                    }
                }
            },
            width: 100
        },{
            text : 'Payment Type',
            columns : [{
                width: 160,
                align : 'right',
                renderer : Ext.util.Format.numberRenderer('00000000.00'),
                reference: 'payUnits1',
                dataIndex: 'payUnits1',
                menuDisabled: true,
                minValue : 0,
                editor: {
                    xtype: 'numberfield',
                    hideTrigger: true,
                    decimalPrecision: 2,
                    allowBlank: true,
                    minValue : 0,
                    allowNegative: false,
                    maxValue : 99999999.99,
                    maxLength : 10,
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
                            blur: 'onPayTypeBlur'
                        }
                    }, {
                        xtype : 'hiddenfield',
                        fieldLabel : 'Pay Type Id',
                        reference : 'payTypeIdTxtField1',
                        name : 'payTypeId'
                    }, {
                        xtype : 'button',
                        iconCls : 'magnifier-icon',
                        tooltip : 'Find PayType',
                        reference: '_1',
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
                    reference : 'payTypeDescription1',
                    name : 'payTypeDescription',
                    fieldStyle: {
                        'font-size': '12px',
                    }
                },{
                    xtype : 'fieldcontainer',
                    layout : 'hbox',
                    width : 150,
                    align: 'center',
                    margin : '-5 0 0 0',
                    defaults : {
                        labelSeparator : ''
                    },
                    items : [{
                        xtype: 'button',
                        iconCls: 'fa fa-close',
                        tooltip: 'Clear Pay Type',
                        reference: '_1',
                        handler: 'onClearPayType',
                        margin: '0 0 0 5',
                        width : 20,
                        height : 20
                    },{
                        xtype : 'checkbox',
                        width : 40,
                        margin : '0 0 0 20',
                        fieldLabel : 'Amount',
                        labelWidth : 40,
                        dataindex : 'amt1',
                        reference : 'amt1',
                    }, {
                        xtype : 'button',
                        iconCls: 'x-fa fa-trash',
                        tooltip : 'Delete Pay Type',
                        handler : 'onDeletePayType',
                        reference: '_1',
                        margin : '0 0 0 38',
                        width : 20,
                        height : 20,
                        style: {
                            background: 'white',
                            borderColor: 'white',
                            color: 'white'
                        }

                    }]
                }]
            },{
                width: 160,
                align : 'right',
                renderer : Ext.util.Format.numberRenderer('00000000.00'),
                reference: 'payUnits2',
                dataIndex: 'payUnits2',
                menuDisabled: true,
                minValue : 0,
                editor: {
                    xtype: 'numberfield',
                    hideTrigger : true,
                    decimalPrecision : 2,
                    allowBlank: true,
                    minValue : 0,
                    allowNegative: false,
                    maxValue : 99999999.99,
                    maxLength : 10,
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
                        reference : 'payTypeTxtField2',
                        listeners : {
                            specialkey : 'onEnterPayTypeDetailByPayType',
                            blur: 'onPayTypeBlur'
                        }
                    }, {
                        xtype : 'hiddenfield',
                        fieldLabel : 'Pay Type Id',
                        reference : 'payTypeIdTxtField2',
                        name : 'payTypeId'
                    }, {
                        xtype : 'button',
                        iconCls : 'magnifier-icon',
                        tooltip : 'Find PayType',
                        reference: '_2',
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
                    reference : 'payTypeDescription2',
                    name : 'payTypeDescription'
                },{
                    xtype : 'fieldcontainer',
                    layout : 'hbox',
                    width : 150,
                    align: 'center',
                    margin : '-5 0 0 0',
                    defaults : {
                        labelSeparator : ''
                    },
                    items : [{
                        xtype: 'button',
                        iconCls: 'fa fa-close',
                        tooltip: 'Clear Pay Type',
                        reference: '_2',
                        handler: 'onClearPayType',
                        margin: '0 0 0 5',
                        width : 20,
                        height : 20,
                    },{
                        xtype : 'checkbox',
                        width : 40,
                        margin : '0 0 0 20',
                        fieldLabel : 'Amount',
                        labelWidth : 40,
                        dataindex : 'amt2',
                        reference : 'amt2',
                    }, {
                        xtype : 'button',
                        iconCls: 'x-fa fa-trash',
                        tooltip : 'Delete Pay Type',
                        handler : 'onDeletePayType',
                        reference: '_2',
                        margin : '0 0 0 38',
                        width : 20,
                        height : 20,
                        style: {
                            background: 'white',
                            borderColor: 'white',
                            color: 'white'
                        }

                    }]
                }]
            },{
                width: 160,
                align : 'right',
                renderer : Ext.util.Format.numberRenderer('00000000.00'),
                reference: 'payUnits3',
                dataIndex: 'payUnits3',
                menuDisabled: true,
                minValue : 0,
                editor: {
                    xtype: 'numberfield',
                    hideTrigger : true,
                    decimalPrecision : 2,
                    allowBlank: true,
                    minValue : 0,
                    allowNegative: false,
                    maxValue : 99999999.99,
                    maxLength : 10,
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
                        reference : 'payTypeTxtField3',
                        listeners : {
                            specialkey : 'onEnterPayTypeDetailByPayType',
                            blur: 'onPayTypeBlur'
                        }
                    }, {
                        xtype : 'hiddenfield',
                        fieldLabel : 'Pay Type Id',
                        reference : 'payTypeIdTxtField3',
                        name : 'payTypeId'
                    }, {
                        xtype : 'button',
                        iconCls : 'magnifier-icon',
                        tooltip : 'Find PayType',
                        reference: '_3',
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
                    reference : 'payTypeDescription3',
                    name : 'payTypeDescription'
                },{
                    xtype : 'fieldcontainer',
                    layout : 'hbox',
                    width : 150,
                    align: 'center',
                    margin : '-5 0 0 0',
                    defaults : {
                        labelSeparator : ''
                    },
                    items : [{
                        xtype: 'button',
                        iconCls: 'fa fa-close',
                        tooltip: 'Clear Pay Type',
                        reference: '_3',
                        handler: 'onClearPayType',
                        margin: '0 0 0 5',
                        width : 20,
                        height : 20,
                    },{
                        xtype : 'checkbox',
                        width : 40,
                        margin : '0 0 0 20',
                        fieldLabel : 'Amount',
                        labelWidth : 40,
                        dataindex : 'amt3',
                        reference : 'amt3',
                    }, {
                        xtype : 'button',
                        iconCls: 'x-fa fa-trash',
                        tooltip : 'Delete Pay Type',
                        handler : 'onDeletePayType',
                        reference: '_3',
                        margin : '0 0 0 38',
                        width : 20,
                        height : 20,
                        style: {
                            background: 'white',
                            borderColor: 'white',
                            color: 'white'
                        }

                    }]
                }]
            },{
                width: 160,
                align : 'right',
                renderer : Ext.util.Format.numberRenderer('00000000.00'),
                reference: 'payUnits4',
				minValue : 0,
                dataIndex: 'payUnits4',
                menuDisabled: true,
                editor: {
                    xtype: 'numberfield',
                    hideTrigger : true,
                    decimalPrecision : 2,
                    allowBlank: true,
					minValue : 0,
                    allowNegative: false,
                    maxValue : 99999999.99,
                    maxLength : 10,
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
                        reference : 'payTypeTxtField4',
                        listeners : {
                            specialkey : 'onEnterPayTypeDetailByPayType',
                            blur: 'onPayTypeBlur'
                        }
                    }, {
                        xtype : 'hiddenfield',
                        fieldLabel : 'Pay Type Id',
                        reference : 'payTypeIdTxtField4',
                        name : 'payTypeId'
                    }, {
                        xtype : 'button',
                        iconCls : 'magnifier-icon',
                        tooltip : 'Find PayType',
                        reference: '_4',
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
                    xtype : 'fieldcontainer',
                    layout : 'hbox',
                    width : 150,
                    align: 'center',
                    margin : '-5 0 0 0',
                    defaults : {
                        labelSeparator : ''
                    },
                    items : [{
                        xtype: 'button',
                        iconCls: 'fa fa-close',
                        tooltip: 'Clear Pay Type',
                        reference: '_4',
                        handler: 'onClearPayType',
                        margin: '0 0 0 5',
                        width : 20,
                        height : 20,
                    },{
                        xtype : 'checkbox',
                        width : 40,
                        margin : '0 0 0 20',
                        fieldLabel : 'Amount',
                        labelWidth : 40,
                        dataindex : 'amt4',
                        reference : 'amt4',
                    }, {
                        xtype : 'button',
                        iconCls: 'x-fa fa-trash',
                        tooltip : 'Delete Pay Type',
                        handler : 'onDeletePayType',
                        reference: '_4',
                        margin : '0 0 0 38',
                        width : 20,
                        height : 20,
                        style: {
                            background: 'white',
                            borderColor: 'white',
                            color: 'white'
                        }

                    }]
                }]
            },{
                width: 160,
                align : 'right',
                renderer : Ext.util.Format.numberRenderer('00000000.00'),
                reference: 'payUnits5',
                dataIndex: 'payUnits5',
                menuDisabled: true,
				minValue : 0,
                editor: {
                    xtype: 'numberfield',
                    hideTrigger : true,
                    decimalPrecision : 2,
                    allowBlank: true,
					minValue : 0,
                    allowNegative: false,
                    maxValue : 99999999.99,
                    maxLength : 10,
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
                        reference : 'payTypeTxtField5',
                        listeners : {
                            specialkey : 'onEnterPayTypeDetailByPayType',
                            blur: 'onPayTypeBlur'
                        }
                    }, {
                        xtype : 'hiddenfield',
                        fieldLabel : 'Pay Type Id',
                        reference : 'payTypeIdTxtField5',
                        name : 'payTypeId'
                    }, {
                        xtype : 'button',
                        iconCls : 'magnifier-icon',
                        tooltip : 'Find PayType',
                        reference: '_5',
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
                    xtype : 'fieldcontainer',
                    layout : 'hbox',
                    width : 150,
                    align: 'center',
                    margin : '-5 0 0 0',
                    defaults : {
                        labelSeparator : ''
                    },
                    items : [{
                        xtype: 'button',
                        iconCls: 'fa fa-close',
                        tooltip: 'Clear Pay Type',
                        reference: '_5',
                        handler: 'onClearPayType',
                        margin: '0 0 0 5',
                        width : 20,
                        height : 20,
                    },{
                        xtype : 'checkbox',
                        width : 40,
                        margin : '0 0 0 20',
                        fieldLabel : 'Amount',
                        labelWidth : 40,
                        dataindex : 'amt5',
                        reference : 'amt5',
                    }, {
                        xtype : 'button',
                        iconCls: 'x-fa fa-trash',
                        tooltip : 'Delete Pay Type',
                        handler : 'onDeletePayType',
                        reference: '_5',
                        margin : '0 0 0 38',
                        width : 20,
                        height : 20,
                        style: {
                            background: 'white',
                            borderColor: 'white',
                            color: 'white'
                        }

                    }]
                }]
            },{
                width: 160,
                hidden: true,
                align : 'right',
                renderer : Ext.util.Format.numberRenderer('00000000.00'),
                reference: 'payUnits6',
                dataIndex: 'payUnits6',
                menuDisabled: true,
				minValue : 0,
                editor: {
                    xtype: 'numberfield',
                    hideTrigger : true,
                    decimalPrecision : 2,
                    allowBlank: true,
					minValue : 0,
                    allowNegative: false,
                    maxValue : 99999999.99,
                    maxLength : 10,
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
                        reference : 'payTypeTxtField6',
                        listeners : {
                            specialkey : 'onEnterPayTypeDetailByPayType',
                            blur: 'onPayTypeBlur'
                        }
                    }, {
                        xtype : 'hiddenfield',
                        fieldLabel : 'Pay Type Id',
                        reference : 'payTypeIdTxtField6',
                        name : 'payTypeId'
                    }, {
                        xtype : 'button',
                        iconCls : 'magnifier-icon',
                        tooltip : 'Find PayType',
                        reference: '_6',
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
                    xtype : 'fieldcontainer',
                    layout : 'hbox',
                    width : 150,
                    align: 'center',
                    margin : '-5 0 0 0',
                    defaults : {
                        labelSeparator : ''
                    },
                    items : [{
                        xtype: 'button',
                        iconCls: 'fa fa-close',
                        tooltip: 'Clear Pay Type',
                        reference: '_6',
                        handler: 'onClearPayType',
                        margin: '0 0 0 5',
                        width : 20,
                        height : 20,
                    },{
                        xtype : 'checkbox',
                        width : 40,
                        margin : '0 0 0 20',
                        fieldLabel : 'Amount',
                        labelWidth : 40,
                        dataindex : 'amt6',
                        reference : 'amt6',
                    }, {
                        xtype : 'button',
                        iconCls: 'x-fa fa-trash',
                        tooltip : 'Delete Pay Type',
                        handler : 'onDeletePayType',
                        reference: '_6',
                        margin : '0 0 0 38',
                        width : 20,
                        height : 20,
                        style: {
                            background: 'white',
                            borderColor: 'white',
                            color: 'white'
                        }

                    }]
                }]
            },{
                width: 160,
                hidden: true,
                align : 'right',
                renderer : Ext.util.Format.numberRenderer('00000000.00'),
                reference: 'payUnits7',
                dataIndex: 'payUnits7',
                menuDisabled: true,
				minValue : 0,
                editor: {
                    xtype: 'numberfield',
                    hideTrigger : true,
                    decimalPrecision : 2,
                    allowBlank: true,
					minValue : 0,
                    allowNegative: false,
                    maxValue : 99999999.99,
                    maxLength : 10,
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
                        reference : 'payTypeTxtField7',
                        listeners : {
                            specialkey : 'onEnterPayTypeDetailByPayType',
                            blur: 'onPayTypeBlur'
                        }
                    }, {
                        xtype : 'hiddenfield',
                        fieldLabel : 'Pay Type Id',
                        reference : 'payTypeIdTxtField7',
                        name : 'payTypeId'
                    }, {
                        xtype : 'button',
                        iconCls : 'magnifier-icon',
                        tooltip : 'Find PayType',
                        reference: '_7',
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
                    xtype : 'fieldcontainer',
                    layout : 'hbox',
                    width : 150,
                    align: 'center',
                    margin : '-5 0 0 0',
                    defaults : {
                        labelSeparator : ''
                    },
                    items : [{
                        xtype: 'button',
                        iconCls: 'fa fa-close',
                        tooltip: 'Clear Pay Type',
                        reference: '_7',
                        handler: 'onClearPayType',
                        margin: '0 0 0 5',
                        width : 20,
                        height : 20,
                    },{
                        xtype : 'checkbox',
                        width : 40,
                        margin : '0 0 0 20',
                        fieldLabel : 'Amount',
                        labelWidth : 40,
                        dataindex : 'amt7',
                        reference : 'amt7',
                    }, {
                        xtype : 'button',
                        iconCls: 'x-fa fa-trash',
                        tooltip : 'Delete Pay Type',
                        handler : 'onDeletePayType',
                        reference: '_7',
                        margin : '0 0 0 38',
                        width : 20,
                        height : 20,
                        style: {
                            background: 'white',
                            borderColor: 'white',
                            color: 'white'
                        }

                    }]
                }]
            },{
                width: 160,
                hidden: true,
                align : 'right',
                renderer : Ext.util.Format.numberRenderer('00000000.00'),
                reference: 'payUnits8',
                dataIndex: 'payUnits8',
                menuDisabled: true,
				minValue : 0,
                editor: {
                    xtype: 'numberfield',
                    hideTrigger : true,
                    decimalPrecision : 2,
                    allowBlank: true,
					minValue : 0,
                    allowNegative: false,
                    maxValue : 99999999.99,
                    maxLength : 10,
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
                        reference : 'payTypeTxtField8',
                        listeners : {
                            specialkey : 'onEnterPayTypeDetailByPayType',
                            blur: 'onPayTypeBlur'
                        }
                    }, {
                        xtype : 'hiddenfield',
                        fieldLabel : 'Pay Type Id',
                        reference : 'payTypeIdTxtField8',
                        name : 'payTypeId'
                    }, {
                        xtype : 'button',
                        iconCls : 'magnifier-icon',
                        tooltip : 'Find PayType',
                        reference: '_8',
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
                    xtype : 'fieldcontainer',
                    layout : 'hbox',
                    width : 150,
                    align: 'center',
                    margin : '-5 0 0 0',
                    defaults : {
                        labelSeparator : ''
                    },
                    items : [{
                        xtype: 'button',
                        iconCls: 'x-fa fa-times',
                        tooltip: 'Clear Pay Type',
                        reference: '_8',
                        handler: 'onClearPayType',
                        margin: '0 0 0 5',
                        width : 20,
                        height : 20,

                    },{
                        xtype : 'checkbox',
                        width : 40,
                        margin : '0 0 0 20',
                        fieldLabel : 'Amount',
                        labelWidth : 40,
                        dataindex : 'amt8',
                        reference : 'amt8',
                    }, {
                        xtype : 'button',
                        iconCls: 'x-fa fa-trash',
                        tooltip : 'Delete Pay Type',
                        handler : 'onDeletePayType',
                        reference: '_8',
                        margin : '0 0 0 38',
                        width : 20,
                        height : 20,
                        style: {
                            background: 'white',
                            borderColor: 'white',
                            color: 'white'
                        }

                    }]
                }]
            },{
                width: 160,
                hidden: true,
                align : 'right',
                renderer : Ext.util.Format.numberRenderer('00000000.00'),
                reference: 'payUnits9',
                dataIndex: 'payUnits9',
                menuDisabled: true,
                minValue : 0,
                editor: {
                    xtype: 'numberfield',
                    hideTrigger : true,
                    decimalPrecision : 2,
                    allowBlank: true,
                    minValue : 0,
                    allowNegative: false,
                    maxValue : 99999999.99,
                    maxLength : 10,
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
                        reference : 'payTypeTxtField9',
                        listeners : {
                            specialkey : 'onEnterPayTypeDetailByPayType',
                            blur: 'onPayTypeBlur'
                        }
                    }, {
                        xtype : 'hiddenfield',
                        fieldLabel : 'Pay Type Id',
                        reference : 'payTypeIdTxtField9',
                        name : 'payTypeId'
                    }, {
                        xtype : 'button',
                        iconCls : 'magnifier-icon',
                        tooltip : 'Find PayType',
                        reference: '_9',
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
                    xtype : 'fieldcontainer',
                    layout : 'hbox',
                    width : 150,
                    align: 'center',
                    margin : '-5 0 0 0',
                    defaults : {
                        labelSeparator : ''
                    },
                    items : [{
                        xtype: 'button',
                        iconCls: 'fa fa-close',
                        tooltip: 'Clear Pay Type',
                        reference: '_9',
                        handler: 'onClearPayType',
                        margin: '0 0 0 5',
                        width : 20,
                        height : 20,
                    },{
                        xtype : 'checkbox',
                        width : 40,
                        margin : '0 0 0 20',
                        fieldLabel : 'Amount',
                        labelWidth : 40,
                        dataindex : 'amt9',
                        reference : 'amt9',
                    }, {
                        xtype : 'button',
                        iconCls: 'x-fa fa-trash',
                        tooltip : 'Delete Pay Type',
                        handler : 'onDeletePayType',
                        reference: '_9',
                        margin : '0 0 0 38',
                        width : 20,
                        height : 20,
                        style: {
                            background: 'white',
                            borderColor: 'white',
                            color: 'white'
                        }

                    }]
                }]
            },{
                width: 160,
                hidden: true,
                align : 'right',
                renderer : Ext.util.Format.numberRenderer('00000000.00'),
                reference: 'payUnits10',
                dataIndex: 'payUnits10',
                menuDisabled: true,
                minValue : 0,
                editor: {
                    xtype: 'numberfield',
                    hideTrigger : true,
                    decimalPrecision : 2,
                    allowBlank: true,
                    minValue : 0,
                    allowNegative: false,
                    maxValue : 99999999.99,
                    maxLength : 10,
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
                        reference : 'payTypeTxtField10',
                        listeners : {
                            specialkey : 'onEnterPayTypeDetailByPayType',
                            blur: 'onPayTypeBlur'
                        }
                    }, {
                        xtype : 'hiddenfield',
                        fieldLabel : 'Pay Type Id',
                        reference : 'payTypeIdTxtField10',
                        name : 'payTypeId'
                    }, {
                        xtype : 'button',
                        iconCls : 'magnifier-icon',
                        tooltip : 'Find PayType',
                        reference: '_10',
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
                    xtype : 'fieldcontainer',
                    layout : 'hbox',
                    width : 150,
                    align: 'center',
                    margin : '-5 0 0 0',
                    defaults : {
                        labelSeparator : ''
                    },
                    items : [{
                        xtype: 'button',
                        iconCls: 'fa fa-close',
                        tooltip: 'Clear Pay Type',
                        reference: '_10',
                        handler: 'onClearPayType',
                        margin: '0 0 0 5',
                        width : 20,
                        height : 20,
                    },{
                        xtype : 'checkbox',
                        width : 40,
                        margin : '0 0 0 20',
                        fieldLabel : 'Amount',
                        labelWidth : 40,
                        dataindex : 'amt10',
                        reference : 'amt10',
                    }, {
                        xtype : 'button',
                        iconCls: 'x-fa fa-trash',
                        tooltip : 'Delete Pay Type',
                        handler : 'onDeletePayType',
                        reference: '_10',
                        margin : '0 0 0 38',
                        width : 20,
                        height : 20,
                        style: {
                            background: 'white',
                            borderColor: 'white',
                            color: 'white'
                        }

                    }]
                }]
            }]
        }],
        listeners : {
            itemclick : 'onBatchDefaultsGridRecordSelect',
        },
        store:{
            fields: ['workStartDate', 'workEndDate', 'workLocation', 'payUnits1', 'payUnits2', 'payUnits3', 'payUnits4', 'payUnits5', 'payUnits6', 'payUnits7', 'payUnits8', 'payUnits9', 'payUnits10', 'payTypeDescription1', 'payTypeDescription2', 'payTypeDescription3', 'payTypeDescription4', 'payTypeDescription5', 'payTypeDescription6', 'payTypeDescription7', 'payTypeDescription8', 'payTypeDescription9', 'payTypeDescription10', 'amt1', 'amt2', 'amt3', 'amt4', 'amt5', 'amt6', 'amt7', 'amt8', 'amt9', 'amt10']
        }
    }],
    listeners: {
        afterrender: 'onBatchDefaultsAfterRender',
        beforeClose: 'onBeforeClose'
    }
})