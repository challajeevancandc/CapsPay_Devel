/*
 * Header Section view controller
 */
Ext.define('CapsPay.view.header.HeaderController',
		{
			extend : 'Ext.app.ViewController',
			alias : 'controller.headerctrl',
			// Log off button code
			onLogOffBtnClick : function(btn, event, eOpts) {
				// remove the main view to the viewport
				var mainView = Ext.ComponentQuery.query('app-main')[0];
				mainView.destroy();
				// clear the session storage
				sessionStorage.removeItem("CapsPayLoggedIn");
				// Open login window
				Ext.widget('login');
			},
			// Help button code
			onHelpBtnClick : function(btn, event, eOpts) {
				Ext.Msg.alert('Help', btn.getText());
			},
			
			// Eor Selection Code
			onEorSelection : function(cmb, record, eOpts) {
				//remove the dependent pages based upon Eor selection from tabpanel
				Helper.removeDependentTabItem('isEorHeaderDependent');
				//populate the client header combo based upon eor selection in header section
				var headerClientComboStore = this.getStore('clientComboList');
				Helper.getStoreRecordsBasedUponId(headerClientComboStore,cmb);
				
			},
			// Client Selection Code
			onClientChange : function(field, newVal, oldVal, eOpts) {
				//remove the dependent pages based upon client selection from tabpanel
				Helper.removeDependentTabItem('isClientHeaderDependent');
			},
			// Project Selection Code
			onProjectChange : function(field, newVal, oldVal, eOpts) {
				Ext.Msg.alert('Project', newVal);
			},
			// Batch Selection Code
			onBatchSelectionChange : function(field, newVal, oldVal, eOpts) {
				Ext.Msg.alert('Batch Selection', newVal);
			},
			// Batch Value Change Code
			onBatchChange : function(field, newVal, oldVal, eOpts) {
				Ext.Msg.alert('Batch', newVal);
			},
			setDefaultEorValue : function(store, records, success) {
				if(store.getCount() > 0){
					// setting the EOR COMBO default value(header section) on
					// initialization of view model(header view model)
					var eorCombo = this.lookupReference('cmbHeaderEorList');
					eorCombo.setValue(store.first().data.eorId);
					//populate the client combo based upon eor selection in header section
					var clientComboStore = this.getStore('clientComboList');
					Helper.getStoreRecordsBasedUponId(clientComboStore,eorCombo);
				}

			}
		});
