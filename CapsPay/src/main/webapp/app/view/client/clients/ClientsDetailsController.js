/*
 * clients view controller
 * */
Ext.define('CapsPay.view.client.clients.ClientsDetailsController', {
    extend: 'Ext.app.ViewController',
    alias: 'controller.clientsdetailctrl',
    mixins:['CapsPay.util.CommonToolbarFn'],
    onClientsSelect:function(selModl,selectedRecord,eOpt){
    	this.lookupReference('clientsform').loadRecord(selectedRecord[0]);
    }
});
