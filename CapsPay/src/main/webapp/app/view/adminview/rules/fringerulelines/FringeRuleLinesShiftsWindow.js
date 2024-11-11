Ext.define('CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesShiftsWindow', {
    extend: 'Ext.window.Window',
    xtype: 'rules-fringerulelinesShiftsWindow',
    title: 'Lets name it later',
    requires : ['Ext.container.Container','Ext.window.Window',  'Ext.grid.filters.Filters', 'CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesController', 'CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesModel','Ext.grid.plugin.CellEditing'],
    controller : 'rules-fringerulelines-viewctrl',
    viewModel : {
        type : 'rules-fringerulelines-viewmodel'
    },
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
            selectOnFocus: true,
            minValue: 0,
            maxValue: 99,
            maxLength: 2,
            hideTrigger: true,
            keyNavEnabled: false,
            mouseWheelEnabled: false,
            value: 0,
            forcePrecision: false,
            decimalPrecision: 0,
            labelWidth: 150,
            width: 180,
            fieldStyle: 'width: 20px;',
        }, {
            xtype: 'numberfield',
            fieldLabel: 'Up To',
            reference: 'fullShiftDurationInHoursUpto',
            selectOnFocus: true,
            minValue: 0,
            maxValue: 99,
            maxLength: 2,
            hideTrigger: true,
            keyNavEnabled: false,
            mouseWheelEnabled: false,
            value: 0,
            forcePrecision: false,
            decimalPrecision: 0,
            labelWidth: 30,
            width: 50,
            fieldStyle: 'width: 20px;',
        }, {
            xtype: 'numberfield',
            fieldLabel: 'partial shift duration in hours from',
            reference: 'partialShiftDurationInHoursFrom',
            selectOnFocus: true,
            minValue: 0,
            maxValue: 99,
            maxLength: 2,
            hideTrigger: true,
            keyNavEnabled: false,
            mouseWheelEnabled: false,
            value: 0,
            forcePrecision: false,
            decimalPrecision: 0,
            labelWidth: 150,
            width: 180,
            fieldStyle: 'width: 20px;',
        }, {
            xtype: 'numberfield',
            fieldLabel: 'Up To',
            reference: 'partialShiftDurationInHoursUpto',
            selectOnFocus: true,
            minValue: 0,
            maxValue: 99,
            maxLength: 2,
            hideTrigger: true,
            keyNavEnabled: false,
            mouseWheelEnabled: false,
            value: 0,
            forcePrecision: false,
            decimalPrecision: 0,
            labelWidth: 30,
            width: 50,
            fieldStyle: 'width: 20px;',
        }]
    }, {
        xtype: 'grid',
        region: 'center',
        reference: 'fringeRuleLinesShiftsGrid',
        border: true,
        enableCellEditing: true,
        columnLines: true,
        autoScroll: true,
        //store : Ext.create('CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesModel'),
        plugins: [{
            ptype: 'cellediting',
            clicksToEdit: 1,
            pluginId: 'cellediting',
        }],
        selModel: {
            type: 'checkboxmodel',
        },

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
        }],
        bind : {
            store : '{getFringeLineDetailWelfareDays}'
        },
    }, {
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
            text: 'Cancel',
            iconCls: 'cancel-icon',
            handler: 'onCancelShiftsBtnClick'
        }, {
            xtype: 'button',
            text: 'Add Row',
            iconCls: 'add-icon',
            handler: 'onAddRowBtnClick'
        }, {
            xtype: 'button',
            text: 'Delete',
            iconCls: 'delete-icon',
            handler: 'onDeleteShiftsBtnClick'
        }]
    }],
    listeners: {
        afterRender: 'onShiftsAfterRender'
    }
});