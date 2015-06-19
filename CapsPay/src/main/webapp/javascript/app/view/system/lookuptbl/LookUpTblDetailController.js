/**
 * This is look up table view controller
 * put all handler or listeners login here
 * @author kshahu
 */
Ext.define('CapsPay.view.system.lookuptbl.LookUpTblDetailController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFn'],
    alias: 'controller.lookuptblctrl',
    onLookUpTblSelect:function(view,selectedRecord,item,index,event){
    	if(selectedRecord!=undefined){
    		//Getting the form Object
    		var lookupTblForm=this.lookupReference('lookuptblform');
    		lookupTblForm.loadRecord(selectedRecord);
    		//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
    		this.enableButtonsOnRecordSelection(lookupTblForm);
    	}
    }
});
