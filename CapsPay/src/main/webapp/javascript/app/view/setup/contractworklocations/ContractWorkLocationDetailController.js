/**
 * set up contract work locations detail view controller
 * @author kshahu
 * */

Ext.define('CapsPay.view.setup.contractworklocations.ContractWorkLocationDetailController', {
    extend: 'Ext.app.ViewController',
    alias: 'controller.setupcontractworklocationsdetailctrl',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFn'],
    onContractWorkLocationSelect:function(selModl,selectedRecord,eOpt){
    	if(selectedRecord[0]!=undefined){
    		//Getting the form Object
    		var contractWorkLocationForm=this.lookupReference('setupcontractworklocationform');
    		contractWorkLocationForm.loadRecord(selectedRecord[0]);
    		//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
    		this.enableButtonsOnRecordSelection(contractWorkLocationForm);
    	}
    }

});
