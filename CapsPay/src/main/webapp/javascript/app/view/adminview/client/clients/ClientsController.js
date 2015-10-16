/*
 * Client - clients viewcontroller
 * @author kshahu
 * */
Ext.define('CapsPay.view.adminview.client.clients.ClientsController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.client-clients-viewctrl',
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	initViewModel : function(viewModel){
		var clientListStore = this.getStore('clientList');
		
		var clientBillingPoolComboStore = this.getStore('clientBillingPoolComboList');
		var costGroupComboStore = this.getStore('costGroupComboList');
		var clientParentComboStore = this.getStore('clientParentComboList');
		
		//Populate client list in grid
		clientListStore.getProxy().setExtraParams({
			'eorId' : Helper.getEorId()
			});
		clientListStore.load();
		
		//populate client billing pool combo list
		clientBillingPoolComboStore.getProxy().setExtraParams({
			'eorId' : Helper.getEorId()
			});
		clientBillingPoolComboStore.load();
		
		//populate cost group combo list
		costGroupComboStore.getProxy().setExtraParams({
			'eorId' : Helper.getEorId()
			});
		costGroupComboStore.load();
		
		//populate client combo list
		clientParentComboStore.getProxy().setExtraParams({
			'eorId' : Helper.getEorId()
			});
		clientParentComboStore.load();
	},
	
	onClienTypeSelect : function(cmb, rec, eOpts) {
		var me = this;
		var clientType = me.lookupReference('clientTypeCmb').getValue();
		if ((clientType != null) && (clientType == 'VENUE')) {
			me.lookupReference('cbIsUseShowMaint').enable();
		} else {
			me.lookupReference('cbIsUseShowMaint').disable();
			me.lookupReference('cbIsUseShowMaint').setValue(false);
		}
		
		if ((clientType != null) && (clientType == 'COMMERCIAL')) {
			me.lookupReference('cbWaiveMp').hide();
		} else {
			me.lookupReference('cbWaiveMp').show();
		}
	},
	
	onClientEnter :  function(field, e){
        if (e.getKey() == e.ENTER) {
        	Helper.setClientId(0);
			this.refreshClientList();	
        }
    },
    
    refreshClientList : function(){
    	debugger;
		var eorCombo =  Ext.ComponentQuery.query('#headerEorComboItemId')[0];
    	var clientCombo = this.lookupReference('clientParentCombo');
    	if(Helper.getClientId() > 0){
    		//if user locked to one client, don't fetch data
    		var clientStore = this.getStore('clientParentComboList');
			
			// search for client name in existing store data if not find then make remote method call to feth client list
        	var recordIndex = clientStore.findExact('clientName',clientCombo.getRawValue(), 0, true, false, false);
        	if(recordIndex >= 0){
        		clientStore.sort('clientName', 'Asc');
        		var record = clientStore.getAt(recordIndex);
        		clientCombo.setValue(record.get('clientId'));
        	}
        	else {
        		this.getClientList(eorCombo.getValue(),'', 0);
        	}
    	} else {
    		if(Helper.getEorId() > 0){
    			this.getClientList(eorCombo.getValue(), clientCombo.getRawValue(), null);
    		}
    	}
    },
    
    getClientList : function(eorId,clientName, clientId){
    	var clientStore = this.getStore('clientParentComboList');
    	clientStore.getProxy().setExtraParams({
    		'eorId' : eorId,
    		'clientName' : clientName,
    		'clientId' : clientId
    	});
    	clientStore.load(function(records,operation, success){
    		if(success){
    		}
    		
    	});
    },
});
