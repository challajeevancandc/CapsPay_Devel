/**
 * set up contracts detail view controller
 * @author kshahu
 * */

Ext.define('CapsPay.view.setup.contracts.ContractsDetailController', {
    extend: 'Ext.app.ViewController',
    alias: 'controller.setupcontractsdetailctrl',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFn'],
    onContractsSelect:function(selModl,selectedRecord,eOpt){
    	if(selectedRecord[0]!=undefined){
    		//Getting the form Object
    		var formObj=this.lookupReference('setupcontractsform');
    		formObj.loadRecord(selectedRecord[0]);
    		//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
    		this.enableButtonsOnRecordSelection(formObj);
    	}
    }
});
