/**
 * This is State Min Wage view controller
 * @author svangara
 */
Ext.define('CapsPay.view.system.stateminwages.StateMinWageDetailController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins:['CapsPay.util.CommonToolbarFn'],
    alias: 'controller.stateminwagectrl',
    onStateMinWageSelect:function(view,selectedRecord,item,index,event){
    	if(selectedRecord !=undefined){
    		//Getting the form Object
    		var stateMinWageForm=this.lookupReference('stateminwageform');
    		stateMinWageForm.loadRecord(selectedRecord);
    		//calling this mixin function to enable the toolbar buttons like save/delete/duplicate
    		this.enableButtonsOnRecordSelection(stateMinWageForm);
    	}
    }
});
