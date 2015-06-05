/*
 * overtime rule view controller
 * */
Ext.define('CapsPay.view.rules.ot.otrules.OTRulesDetailController', {
    extend: 'Ext.app.ViewController',
    alias: 'controller.otruledetailctrl',
    mixins:['CapsPay.util.CommonToolbarFn'],
    onOTRuleSelect:function(selModl,selectedRecord,eOpt){
    	this.lookupReference('otrulesform').loadRecord(selectedRecord[0]);
    }
});
