/**
 * set up contract hire locations detail view controller
 * @author kshahu
 * */

Ext.define('CapsPay.view.setup.contracthirelocations.ContractHireLocationDetailController', {
    extend: 'Ext.app.ViewController',
    alias: 'controller.setupcontracthirelocationsdetailctrl',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFn'],
    onContractHireLocationSelect:function(selModl,selectedRecord,eOpt){
    	if(selectedRecord[0]!=undefined){
    		//Getting the form Object
    		var contractHireLocationForm=this.lookupReference('setupcontracthirelocationform');
    		contractHireLocationForm.loadRecord(selectedRecord[0]);
    		//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
    		this.enableButtonsOnRecordSelection(contractHireLocationForm);
    	}
    },
    onHireLocationNameSelect:function(field,newValue,oldValue){
    	this.lookupReference('hireLocationCode').setValue(field.getValue());
    }

});
