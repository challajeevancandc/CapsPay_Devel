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
    		debugger;
    		//Getting the form Object
    		var contractForm=this.lookupReference('setupcontractsform');
    		contractForm.loadRecord(selectedRecord[0]);
    		//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
    		this.enableButtonsOnRecordSelection(contractForm);
    	}
    },
    /*function to provide the copy functionality*/
	 onCopyBtnClick:function(btn){
		 //getting value
		 var copyContractName=this.lookupReference('contractName').getValue()+" - Copy";
		 var copyContractDescription=this.lookupReference('description').getValue()+" - Copy";
		//Getting the form Object
 		var contractForm=this.lookupReference('setupcontractsform').getForm();
 		var formValues=contractForm.getValues();
 		formValues.contractName=copyContractName;
 		formValues.description=copyContractDescription;
 		//setting id field null to insert new record in table
 		formValues.id=null;
		//code to copy record
		 this.showConfirmation(btn,'Confirm that you want to copy this row to "'+copyContractName+'"?','Confirm?',
				 Helper.COPY_OPERATION,Helper.SAVING_MSG,Helper.SAVED_MSG,formValues);
	 }

});
