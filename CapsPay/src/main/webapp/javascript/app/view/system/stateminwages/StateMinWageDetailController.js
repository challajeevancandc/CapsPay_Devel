/**
 * This is State Min Wage view controller
 * put all handler or listeners login here
 */
Ext.define('CapsPay.view.system.stateminwages.StateMinWageDetailController', {
    extend: 'Ext.app.ViewController',
    mixins:['CapsPay.util.CommonToolbarFn'],
    alias: 'controller.stateminwagectrl',
    onStateMinWageSelect:function(selModl,selectedRecord,eOpt){
    	if(selectedRecord[0]!=undefined)
    	this.lookupReference('stateminwageform').loadRecord(selectedRecord[0]);
    }
});
