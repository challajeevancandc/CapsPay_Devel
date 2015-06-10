/**
 * overtime rule assignment  view controller
 * @author kshahu
 * 
 * */

Ext.define('CapsPay.view.rules.overtime.assignment.RuleAssignmentController', {
    extend: 'Ext.app.ViewController',
    alias: 'controller.otruleassignmentctrl',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFn'],
    onOTAssignedRuleSelect:function(selModl,selectedRecord,eOpt){
    	if(selectedRecord[0]!=undefined){
    		//Getting the form Object
    		var formObj=this.lookupReference('app-otassignmentform');
    		formObj.loadRecord(selectedRecord[0]);
    		//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
    		this.enableButtonsOnRecordSelection(formObj);
    	}
    }
});
