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
    // parentViewController : null,
    xtype : 'fringerulelinesShiftsWindow',
    gridReference : 'fringerulelinesShiftsWindowGrid',
    layout: 'border',
    modal: true,
    autoShow: true,
    closable: true,
    isShiftsWindow: true,
    width: 440,
    height: 500,
    reference: 'fringeRuleLinesShiftsWindow',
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
            xtype: 'numberfield',
            fieldLabel: 'Full shift duration in hours from',
            reference: 'fullShiftDurationInHoursFrom',
            selectOnFocus : true,
            minValue : 0,
            maxValue : 99,
            maxLength : 2,
            hideTrigger : true,
            keyNavEnabled : false,
            mouseWheelEnabled : false,
            value : 0,
            forcePrecision : false,
            decimalPrecision : 0,
            labelWidth: 150,
            width: 180,
            fieldStyle: 'width: 20px;',
        }, {
            xtype: 'numberfield',
            fieldLabel: 'Up To',
            reference: 'fullShiftDurationInHoursUpto',
            selectOnFocus : true,
            minValue : 0,
            maxValue : 99,
            maxLength : 2,
            hideTrigger : true,
            keyNavEnabled : false,
            mouseWheelEnabled : false,
            value : 0,
            forcePrecision : false,
            decimalPrecision : 0,
            labelWidth: 30,
            width: 50,
            fieldStyle: 'width: 20px;',
        },{
            xtype: 'numberfield',
            fieldLabel: 'partial shift duration in hours from',
            reference: 'partialShiftDurationInHoursFrom',
            selectOnFocus : true,
            minValue : 0,
            maxValue : 99,
            maxLength : 2,
            hideTrigger : true,
            keyNavEnabled : false,
            mouseWheelEnabled : false,
            value : 0,
            forcePrecision : false,
            decimalPrecision : 0,
            labelWidth: 150,
            width: 180,
            fieldStyle: 'width: 20px;',
        }, {
            xtype: 'numberfield',
            fieldLabel: 'Up To',
            reference: 'partialShiftDurationInHoursUpto',
            selectOnFocus : true,
            minValue : 0,
            maxValue : 99,
            maxLength : 2,
            hideTrigger : true,
            keyNavEnabled : false,
            mouseWheelEnabled : false,
            value : 0,
            forcePrecision : false,
            decimalPrecision : 0,
            labelWidth: 30,
            width: 50,
            fieldStyle: 'width: 20px;',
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

        plugins : [{
            ptype : 'cellediting',
            clicksToEdit : 1,
            pluginId : 'cellediting',
        }],
        selModel: {
            type: 'checkboxmodel',
        },

        columns: [{
            text: 'Total partial shifts in a week',
            dataIndex: 'partialShiftsInWeek',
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

            // text: 'Delete',
            // forceSelection: true,
            // selectOnFocus: true,
            // editor: {
            //     xtype: 'button',
            //     selectOnFocus: true,
            //     iconCls: 'x-fa fa-trash',
            //     tooltip: 'Delete Row',
            //     width: 20,
            //     height: 20,
            //     style: {
            //         background: 'white',
            //         borderColor: 'white',
            //         color: 'red',
            //         cursor: 'pointer'
            //     }
            // }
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
            handler: 'onSaveShiftsBtnClick',

        },{
            xtype: 'button',
            text: 'Add Row',
            iconCls: 'add-icon',
            handler: 'onAddRowBtnClick',

        },{
            xtype: 'button',
            text;
        ,{
            xtype : 'container',
            layout : 'hbox',
            maxWidth: 700,
            width: 700,
            height: 20,
            margin: '0 0 0 0',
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
        }]
    }],
    listeners : {
        afterRender : 'onShiftsAfterRender',
        beforeClose: 'onBeforeClose'

    }
});