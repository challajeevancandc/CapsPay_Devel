/**
 * Vendor Search window view
 *
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesShiftsWindow', {
    extend : 'Ext.window.Window',
    recquires : ['Ext.window.Window','CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesShiftsWindowModel','CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesShiftsWindowController','Ext.grid.filters.Filters','Ext.grid.plugin.CellEditing'],
    title: 'Lets name it later',
    controller : 'rules-fringerulelinesShifts-viewctrl',
    viewModel : {
        type : 'rules-fringerulelinesShifts-viewmodel'
    },
    layout: 'border',
    modal: true,
    autoShow: false,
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
            handler: 'onSaveShiftsBtnClick'
        }, {
            xtype: 'button',
            text: 'Clear',
            iconCls: 'cancel-icon',
            handler: 'onClrBtnClick'
        },{
            xtype: 'button',
            text: 'Add Row',
            iconCls: 'add-icon',
            handler: 'onAddRowBtnClick'
        }]
    }],
    listeners : {
        afterRender : 'onShiftsAfterRender'
    }
});