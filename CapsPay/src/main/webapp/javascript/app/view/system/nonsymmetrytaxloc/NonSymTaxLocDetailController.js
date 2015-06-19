/**
* view controller of system's NonSymTaxLocation view
* @author svangara
*/

Ext.define('CapsPay.view.system.nonsymmetrytaxloc.NonSymTaxLocDetailController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFn'],
    alias: 'controller.nonsymtaxlocviewctrl',
    onNonSymTaxLocSelect:function(view,selectedRecord,item,index,event){
    	if(selectedRecord !=undefined){
    		//Getting the form Object
    		var nonSymTaxLocForm=this.lookupReference('nonsymtaxlocform');
    		nonSymTaxLocForm.loadRecord(selectedRecord[0]);
    		//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
    		this.enableButtonsOnRecordSelection(nonSymTaxLocForm);
    	}
    }
});
