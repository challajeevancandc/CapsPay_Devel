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
			
			// EOR Selection Code
			onEORSelection : function(cmb, record, eOpts) {
				debugger;
				//populate the client combo based upon eor selection in header section
				var clientComboStore = this.getStore('clientComboList');
				Helper.getStoreRecordsBasedUponId(clientComboStore,cmb);
				
				// Ext.Msg.alert('EOR', cmb.getRawValue());
				var costGroupForm = Ext.ComponentQuery
						.query('setup-costgroupdetail')[0];
				var categorytypeForm = Ext.ComponentQuery
						.query('setup-categorytypedetail')[0];
				var signatoryMaintenanceForm = Ext.ComponentQuery
						.query('setup-signatorymaintenancedetail')[0];
				var overHeadTypeForm = Ext.ComponentQuery
						.query('setup-overheadtypedetail')[0];
				var costGroupDetailsForm = Ext.ComponentQuery
						.query('setup-costgroupdetails')[0];
				var glAccountForm = Ext.ComponentQuery
						.query('eor-glaccountdetail')[0];

				if (costGroupForm != undefined || categorytypeForm != undefined
						|| signatoryMaintenanceForm != undefined
						|| overHeadTypeForm != undefined
						|| costGroupDetailsForm != undefined
						|| glAccountForm != undefined) {
					Ext.ComponentQuery.query('#centerTabPanelItemId')[0]
							.remove(costGroupForm);
					Ext.ComponentQuery.query('#centerTabPanelItemId')[0]
							.remove(categorytypeForm);
					Ext.ComponentQuery.query('#centerTabPanelItemId')[0]
							.remove(signatoryMaintenanceForm);
					Ext.ComponentQuery.query('#centerTabPanelItemId')[0]
							.remove(overHeadTypeForm);
					Ext.ComponentQuery.query('#centerTabPanelItemId')[0]
							.remove(costGroupDetailsForm);
					Ext.ComponentQuery.query('#centerTabPanelItemId')[0]
							.remove(glAccountForm);
				}

			},
			// Client Selection Code
			onClientChange : function(field, newVal, oldVal, eOpts) {
				Ext.Msg.alert('Client', newVal);
			},
			// Project Selection Code
			onProjectChange : function(field, newVal, oldVal, eOpts) {
				Ext.Msg.alert('Project', newVal);
			},
			// Batch Selection Code
			onBatchSelectionChange : function(cycleBtn, activeItem) {
				Ext.Msg.alert('Batch Selection', activeItem.text);
			},
			// Batch Value Change Code
			onBatchChange : function(field, newVal, oldVal, eOpts) {
				Ext.Msg.alert('Batch', newVal);
			},
			setDefaultEorValue : function(store, records, success) {
				// setting the EOR COMBO default value(header section) on
				// initialization of view model(header view model)
				var eorCombo = this.lookupReference('cmbHeaderEorList');
				eorCombo.setValue(store.first().data.id);
				//populate the client combo based upon eor selection in header section
				var clientComboStore = this.getStore('clientComboList');
				Helper.getStoreRecordsBasedUponId(clientComboStore,eorCombo);

			}
		});
