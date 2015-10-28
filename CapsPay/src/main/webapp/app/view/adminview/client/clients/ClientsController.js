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
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var clientBillingPoolComboStore = this.getStore('clientBillingPoolComboList');
		var costGroupComboStore = this.getStore('costGroupComboList');
		var clientParentComboStore = this.getStore('clientParentComboList');
		
		//Populate client list in grid
		clientListStore.getProxy().setExtraParams({
			'eorId' : eorCmb.getValue()
			});
		clientListStore.load();
		
		//populate client billing pool combo list
		clientBillingPoolComboStore.getProxy().setExtraParams({
			'eorId' : eorCmb.getValue()
			});
		clientBillingPoolComboStore.load();
		
		//populate cost group combo list
		costGroupComboStore.getProxy().setExtraParams({
			'eorId' : eorCmb.getValue()
			});
		costGroupComboStore.load();
		
		//populate client combo list
		clientParentComboStore.getProxy().setExtraParams({
			'eorId' : eorCmb.getValue()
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
    
    getClientList : function(eorId, clientName, clientId){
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
    onClientNameEnter : function(field, e){
        if (e.getKey() == e.ENTER) {
			this.onClientName();	
        } else if (e.getKey() == e.TAB) {
			this.onClientName();	
        }
    },
    onClientName : function() {
    	debugger;
		var me = this;
		var clientName = me.lookupReference('txtClientName').getValue();
		var userIdPrefix = me.lookupReference('txtUserIdPrefix');
		userIdPrefix.setValue();
		if ((userIdPrefix.getValue().length < 1) && (clientName.length > 0)) {
			var prefix = clientName.replace(/\s/g,"").toLowerCase();
			prefix = prefix.replace(".", "");
			prefix = prefix.replace("@", "");
			prefix = prefix.replace("-", "");
			prefix = prefix.replace("/", "");
			prefix = prefix.replace("\\", "");
			if (prefix.length > 8) {
				prefix = prefix.substring(0, 8);
			}
			userIdPrefix.setValue(prefix);
		}
	},
	
	onProducersWeekSow : function() {
    	var me = this;
		var cmbProducersWeekSow = me.lookupReference('cmbProducersWeekSow').getValue();
		var dfStartOfProducersWeek = me.lookupReference('dfStartOfProducersWeek');
		
		if (cmbProducersWeekSow == 'ANY') {
			dfStartOfProducersWeek.setDisabledDays();
		} else if (cmbProducersWeekSow == 'SUNONLY') {
			
		} else {
			
		}
	},
 // Saving/Updating the form
	onSaveBtnClick : function(btn) {
		debugger;
		this.currentForm = this.lookupReference('clientsForm');
		this.currentGrid = this.lookupReference('clientsGrid');
		var eorCombo =  Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var txtFeinNumber = this.lookupReference('txtFeinNumber').getValue();
		txtFeinNumber = txtFeinNumber.replace("-", "");
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.feinNumber = txtFeinNumber;
		formFieldValues.eorId = eorCombo.getValue();
		
		if(this.currentForm.isValid()){
			if (formFieldValues.clientId != null && formFieldValues.clientId != '') { // update the record
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		}
	},
});
