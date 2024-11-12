Ext.define('CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesShiftsWindow',{
    extend: 'Ext.window.Window',
    // alias: 'widget.fringerulelinesform',
    recquires: ['Ext.window.Window','CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesController', 'Ext.grid.filters.Filters','Ext.grid.plugin.CellEditing'],
    title: 'Lets name it later',
    controller : 'rules-fringerulelines-viewctrl',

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
        reference: 'fringeRuleLinesShiftsGrid',
        border: true,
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
        bind: {
            store : {
                data : [
                    {fringeLineDetailWelfareDayId:0,fringeLineDetailId:0,totalPartialShiftsInWeek:1,totalFringe:1,isDeleted :0,createdBy:null,updatedBy:null,updatedDate:null,updateCount:0},
                    {fringeLineDetailWelfareDayId:0,fringeLineDetailId:0,totalPartialShiftsInWeek:2,totalFringe:2,isDeleted :0,createdBy:null,updatedBy:null,updatedDate:null,updateCount:0},
                    {fringeLineDetailWelfareDayId:0,fringeLineDetailId:0,totalPartialShiftsInWeek:3,totalFringe:3,isDeleted :0,createdBy:null,updatedBy:null,updatedDate:null,updateCount:0},
                    {fringeLineDetailWelfareDayId:0,fringeLineDetailId:0,totalPartialShiftsInWeek:4,totalFringe:4,isDeleted :0,createdBy:null,updatedBy:null,updatedDate:null,updateCount:0},
                    {fringeLineDetailWelfareDayId:0,fringeLineDetailId:0,totalPartialShiftsInWeek:5,totalFringe:5,isDeleted :0,createdBy:null,updatedBy:null,updatedDate:null,updateCount:0},
                    {fringeLineDetailWelfareDayId:0,fringeLineDetailId:0,totalPartialShiftsInWeek:5,totalFringe:5,isDeleted :0,createdBy:null,updatedBy:null,updatedDate:null,updateCount:0}
                ]
            }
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
            text: 'Cancel',
            iconCls: 'cancel-icon',
            handler: 'onCancelShiftsBtnClick'
        },{
            xtype: 'button',
            text: 'Add Row',
            iconCls: 'add-icon',
            handler: 'onAddRowBtnClick'
        },{
            xtype: 'button',
            text: 'Delete',
            iconCls: 'delete-icon',
            handler: 'onDeleteShiftsBtnClick'
        }]
    }]
});