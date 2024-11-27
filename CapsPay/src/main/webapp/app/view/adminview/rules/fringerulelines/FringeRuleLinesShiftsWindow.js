/**
 * Vendor Search window view
 *
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesShiftsWindow', {
    extend : 'Ext.window.Window',
    requires : ['Ext.window.Window','CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesShiftsWindowController', 'CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesShiftsWindowModel'],
    controller : 'rules-fringerulelines-fringerulelinesshiftswindow-viewctrl',
    viewModel : {
        type : 'rules-fringerulelines-fringerulelinesShifts-viewmodel'
    },
    xtype : 'fringerulelinesShiftsWindow',
    title : 'Shifts',
    gridReference : 'fringerulelinesShiftsWindowGrid',
    layout: 'border',
    modal: true,
    autoShow: false,
    closable: true,
    isShiftsWindow: true,
    width: 450,
    height: 400,
    reference: 'fringeRuleLinesShiftsWindow',
    items: [{
        region: 'north',
        xtype: 'container',
        layout: 'column',
        bodyPadding: 10,
        maxWidth: 450,
        frame: true,
        padding: '0 10 0 0',
        style: {
            background: 'white'
        },
        items: [{
            xtype: 'fieldcontainer',
            maxWidth: 400,
            margin: '5 0 0 5',
            layout: 'vbox',
            items: [{
                xtype: 'fieldcontainer',
                layout: 'hbox',
                maxWidth: 350,
                items: [{
                    xtype: 'numberfield',
                    fieldLabel: 'Full shift duration in hours from',
                    reference: 'fullShiftDurationInHoursFrom',
                    selectOnFocus : true,
                    allowDecimals: false,
                    minValue : 0,
                    maxValue : 99,
                    maxLength : 2,
                    hideTrigger : true,
                    keyNavEnabled : false,
                    mouseWheelEnabled : false,
                    value : 0,
                    forcePrecision : false,
                    decimalPrecision : 0,
                    labelWidth: 200,
                    maxWidth: 230,
                }, {
                    xtype: 'numberfield',
                    fieldLabel: 'Up To',
                    margin: '0 0 0 20',
                    reference: 'fullShiftDurationInHoursUpto',
                    selectOnFocus : true,
                    allowDecimals: false,
                    minValue : 0,
                    //maxValue : 99,
                    maxLength : 2,
                    hideTrigger : true,
                    keyNavEnabled : false,
                    mouseWheelEnabled : false,
                    value : 0,
                    forcePrecision : false,
                    decimalPrecision : 0,
                    labelWidth: 45,
                    maxWidth: 85,
                }]
            },{
                xtype: 'fieldcontainer',
                layout: 'hbox',
                maxWidth: 350,
                items: [{
                    xtype: 'numberfield',
                    // margin: '5 0 0 0',
                    fieldLabel: 'Partial shift duration in hours from',
                    reference: 'partialShiftDurationInHoursFrom',
                    selectOnFocus : true,
                    allowDecimals: false,
                    minValue : 0,
                    maxValue : 99,
                    maxLength : 2,
                    hideTrigger : true,
                    keyNavEnabled : false,
                    mouseWheelEnabled : false,
                    value : 0,
                    forcePrecision : false,
                    decimalPrecision : 0,
                    labelWidth: 200,
                    maxWidth: 230,

                }, {
                    xtype: 'numberfield',
                    fieldLabel: 'Up To',
                    margin: '0 0 0 20',
                    reference: 'partialShiftDurationInHoursUpto',
                    selectOnFocus : true,
                    allowDecimals: false,
                    minValue : 0,
                    maxValue : 99,
                    maxLength : 2,
                    hideTrigger : true,
                    keyNavEnabled : false,
                    mouseWheelEnabled : false,
                    value : 0,
                    forcePrecision : false,
                    decimalPrecision : 0,
                    labelWidth: 45,
                    maxWidth: 85,
                }]
            }]
        },{
            xtype : 'container',
            layout : 'hbox',
            maxWidth: 400,
            margin : '5 0 0 5',
            defualts : {
                labelSeparator : ''
            },
            items : [{
                xtype : 'displayfield',
                labelWidth : 100,
                fieldLabel : 'Last updated By',
            }, {
                xtype : 'displayfield',
                name : 'userId',
                reference : 'lastUpdatedBy'
            }, {
                xtype : 'displayfield',
                labelSeparator : '',
                margin : '0 0 0 5',
                labelWidth : 15,
                fieldLabel : ' @ '
            }, {
                xtype : 'displayfield',
                margin : '0 0 0 5',
                name : 'updateDatetime',
                reference: 'updateDatetime',
                maxWidth: 250
            }]
        }]
    },{
        xtype: 'grid',
        region: 'center',
        queryMode : 'local',
        // modelName : 'CapsPay.model.rules.FringeLineDetailWelfareDays',
        reference: 'fringeRuleLinesShiftsGrid',
        enableCellEditing: true,
        columnLines: true,
        autoScroll: true,
        frame: true,
        plugins : [{
            ptype : 'cellediting',
            clicksToEdit : 1,
            pluginId : 'cellediting',
        }],
        columns: [{
            text: 'Total partial shifts in a week',
            dataIndex: 'totalPartialShiftsInWeek',
            width: 175,
            editor: {
                xtype: 'numberfield',
                hideTrigger: true,
                decimalPrecision: 2,
                allowBlank: true,
                allowNegative: false,
                maxValue: 99999999.99,
                maxLength: 10,
            }
        }, {
            text: 'Total fringe',
            dataIndex: 'totalFringe',
            width: 150,
            editor: {
                xtype: 'numberfield',
                hideTrigger: true,
                decimalPrecision: 2,
                allowBlank: true,
                allowNegative: false,
                maxValue: 99999999.99,
                maxLength: 10,
            }
        }, {
            xtype: 'actioncolumn',
            width: 20,
            items: [{
                iconCls: 'x-fa fa-trash',
                tooltip: 'Delete Row',
                handler: 'onDelRowBtnClick',
                style: {
                    background: 'white',
                    borderColor: 'white',
                    color: 'red',
                    cursor: 'pointer'
                }
            }],
        }],
        bind : {
            store : '{getFringeLineDetailWelfareDays}'
        }
    },{
        region: 'south',
        xtype: 'container',
        layout: 'hbox',
        items: [{
            xtype: 'button',
            text: 'Save',
            iconCls: 'save-icon',
            reference: 'saveShiftsBtn',
            handler: 'onSaveShiftsBtnClick',

        },{
            xtype: 'button',
            text: 'Add Row',
            iconCls: 'add-icon',
            reference: 'addRowBtn',
            handler: 'onAddRowBtnClick',

        },{
            xtype: 'button',
            text: 'Refresh',
            iconCls: 'refresh-icon',
            handler: 'onRefreshBtnClick'
        }]
    }],
    listeners : {
        afterRender : 'onShiftsAfterRender',
        beforeClose: 'onBeforeClose'

    }
});