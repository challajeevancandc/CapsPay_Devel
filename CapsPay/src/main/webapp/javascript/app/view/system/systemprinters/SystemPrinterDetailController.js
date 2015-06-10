/**
* view controller of system's SystemPrinter view
* @author svangara
*/

Ext.define('CapsPay.view.system.systemprinters.SystemPrinterDetailController', {
    extend: 'Ext.app.ViewController',
    mixins:['CapsPay.util.CommonToolbarFn'],
    alias: 'controller.systemprinterviewctrl',
    onSystemPrinterSelect:function(selModl,selectedRecord,eOpt){
    	if(selectedRecord[0]!=undefined)
    	this.lookupReference('systemprinterform').loadRecord(selectedRecord[0]);
    }
});
