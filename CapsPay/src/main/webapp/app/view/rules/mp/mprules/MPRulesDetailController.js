/*
 * meal penalty rule view controller
 * */
Ext.define('CapsPay.view.rules.mp.mprules.MPRulesDetailController', {
    extend: 'Ext.app.ViewController',
    alias: 'controller.mpruledetailctrl',
    mixins:['CapsPay.util.CommonToolbarFn'],
    onMPRuleSelect:function(selModl,selectedRecord,eOpt){
    	this.lookupReference('mprulesform').loadRecord(selectedRecord[0]);
    }
});
