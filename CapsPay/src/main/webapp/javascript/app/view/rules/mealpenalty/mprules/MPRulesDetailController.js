/*
 * meal penalty rule view controller
 * @author kshahu
 * */
Ext.define('CapsPay.view.rules.mealpenalty.mprules.MPRulesDetailController', {
    extend: 'Ext.app.ViewController',
    alias: 'controller.mpruledetailctrl',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFn'],
    onMPRuleSelect:function(selModl,selectedRecord,eOpt){
    	if(selectedRecord[0]!=undefined){
    		//Getting the form Object
    		var formObj=this.lookupReference('mprulesform');
    		formObj.loadRecord(selectedRecord[0]);
    		//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
    		this.enableButtonsOnRecordSelection(formObj);
    	}
    }
});
