/*
 * overtime long day rule view controller
 * */
Ext.define('CapsPay.view.rules.ot.longday.LongDayController', {
    extend: 'Ext.app.ViewController',
    alias: 'controller.otlongdayctrl',
    mixins:['CapsPay.util.CommonToolbarFn'],
    onOTLongDayRuleSelect:function(selModl,selectedRecord,eOpt){
    	this.lookupReference('otlongdayform').loadRecord(selectedRecord[0]);
    }
});
