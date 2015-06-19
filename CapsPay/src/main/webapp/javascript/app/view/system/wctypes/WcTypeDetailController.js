/**
* view controller of system's W/c Type view
* @author svangara
*/

Ext.define('CapsPay.view.system.wctypes.WcTypeDetailController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFn'],
    alias: 'controller.wctypeviewctrl',
    onWcTypeSelect:function(selModl,selectedRecord,eOpt){
    	if(selectedRecord[0]!=undefined){
    		//Getting the form Object
    		var formObj=this.lookupReference('wctypeform');
    		formObj.loadRecord(selectedRecord[0]);
    		//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
    		this.enableButtonsOnRecordSelection(formObj);
    	}
    },
    
    onContractTypeSelect:function(cmb,rec,eOpts){
    	debugger;
    	var store=this.getStore('systemWcTypeList');    	
    	//reload records based upon id selection
    	Helper.getStoreRecordsBasedUponId(store,cmb);
		var selectedContractId=this.lookupReference('ComboContractTypeItemId').getValue();
		this.lookupReference('relatedContractType').setValue(selectedContractId);
		//Searching the save button
	 	
    }
});
