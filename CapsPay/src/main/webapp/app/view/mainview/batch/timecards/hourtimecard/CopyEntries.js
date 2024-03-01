
Ext.define('CapsPay.view.mainview.batch.timecards.hourtimecard.CopyEntries',{
    extend : 'Ext.window.Window',
    requires : ['Ext.window.Window','CapsPay.view.mainview.batch.timecards.hourtimecard.HourTimecardController', 'CapsPay.view.mainview.batch.timecards.hourtimecard.HourTimecardModel'],
    controller : 'batch-hourtimecard-viewctrl',
    viewModel : {
        type : 'batch-hourtimecard-viewmodel'
    },

    layout : 'border',
    modal : true,
    autoShow : true,
    closable : true,
    width : 450,
    height : 180,
    title : 'Copy Entries',
    layout : {
        type : 'vbox',
        align : 'stretch',
        pack : 'start'
    },
    items :[{
        xtype : 'fieldcontainer',
        margin : '0 0 0 10',
        border : false,
        bodyPadding : 5,
        defaults : {
            labelSeparator : '',
            margin : '10 0 10 0'
        },items : [{
            xtype : 'checkbox',
            labelWidth : 145,
            margin : '20 0 0 250',
            fieldLabel : 'Exclude Weekends',
            inputValue : 1,
            uncheckedValue : 0,
            checked : true,
            name : 'isExcludeWeekends',
            defaultValue : 1,
            reference : 'isExcludeWeekends'
        },{
            xtype : 'datefield',
            fieldLabel : 'Work Start Date',
            allowBlank : false,
            width : 205,
            margin : '-20 0 0 0',
            format : 'm/d/Y',
            submitFormat : 'D m/d/Y',
            allowBlank : false,
            reference : 'ceWorkStartDateField',
            name : 'workStartDate',
            convert : function(v, record) {
                return Ext.util.Format.date(new Date(record.data.ceWorkStartDateField), Helper.getDefaultDateFormat());
            }

        },{
            xtype : 'datefield',
            fieldLabel : 'Work End Date',
            allowBlank : false,
            width : 205,
            format : 'm/d/Y',
            submitFormat : 'D m/d/Y',
            allowBlank : false,
            selectOnFocus: true,
            reference : 'ceWorkEndDateField',
            name : 'workEndDate',
            convert : function(v, record) {
                return Ext.util.Format.date(new Date(record.data.ceWorkEndDateField), Helper.getDefaultDateFormat());
            }
        }]
    },{
        xtype : 'fieldcontainer',
        margin : '0 0 0 300',
        border : false,
        bodyPadding : 5,
        defaults : {
            labelSeparator : ' ',
        },items : [{
            xtype : 'button',
            text : 'OK',
            handler : 'onOkBtnClick'
        },{
            xtype : 'button',
            margin : '0 0 0 10',
            text : 'Cancel',
            handler : 'oncancelBtnClick'
        }]
    }],
    listeners : {
        afterrender : 'onAfterRender'
    }
});
