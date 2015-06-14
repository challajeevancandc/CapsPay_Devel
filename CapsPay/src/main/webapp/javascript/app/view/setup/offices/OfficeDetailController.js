/**
* view controller of setup's office detail view
* @author kshahu
*/

Ext.define('CapsPay.view.setup.offices.OfficeDetailController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFn'],
    alias: 'controller.setupofficeviewctrl',
    onOfficeSelect:function(selModl,selectedRecord,eOpt){
    	if(selectedRecord[0]!=undefined){
    		//Getting the form Object
    		var officeForm = this.lookupReference('officeform');
    		officeForm.loadRecord(selectedRecord[0]);
    		//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
    		this.enableButtonsOnRecordSelection(officeForm);
    	}
    }
});
