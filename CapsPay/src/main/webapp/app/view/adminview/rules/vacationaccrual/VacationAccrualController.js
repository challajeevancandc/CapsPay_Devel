Ext.define('CapsPay.view.adminview.rules.vacationaccrual.VacationAccrualController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-vacationaccrual-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	initViewModel : function(viewModel) {
		const me = this;
		const clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		me.fetchVacationAccrual(clientCmb.getValue());
		//me.isDeleteBtn.setDisabled(false);
	},
	onAccrualSearchBtnClick : function() {
		const me = this;
		const currentgrid = me.lookupReference('vacationAccrualForm').getValues();
		currentgrid.waitPeriod=parseInt(currentgrid.waitPeriod);
		if (!Ext.isEmpty(currentgrid.waitPeriod)) {
			var paramsObject = {
				waitPeriod : currentgrid.waitPeriod
			};
			Ext.Ajax.request({
				url : 'vacationAccrualController/fetchVacationAccrual',
				timeout : 360000,
				method : 'GET',
				params : paramsObject,
				success : function(response) {
					try {
						var result = Ext.decode(response.responseText);
						var invoiceBalanceForm = me.lookupReference('vacationAccrualForm');

						if (result.length > 0) {
							const invoiceBalanceRecord = Ext.create('CapsPay.model.eor.InvoiceBalance', {});
							Ext.apply(invoiceBalanceRecord.data, result[0]);
							invoiceBalanceForm.loadRecord(invoiceBalanceRecord);
							Ext.MessageBox.hide();
						} else {
							Helper.showMessage('Error', 'No Data found with this Invoice # ' + invoiceNumber + '.', null, Ext.MessageBox.ERROR);
						}
					} catch (ex) {
						// Hide the progress bar upon success of operation
						Ext.MessageBox.hide();
						if (ex.Message) {
							Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
						}
					}
				},
				failure : function(response) {
					if (response.responseText) {
						Ext.Msg.alert('Error', response.responseText);
					}
				}
			});
		}
	},

	onSaveBtnClick : function() {
		const me = this;
		const vacation = [];
		me.setformData(vacation);
		for (let i = 0; i < vacation.length; i++) {
			vacation[i].deleted=0;
		}
		 me.submitFormDetails(vacation);
		me.showProgressWindow('Updating, please wait...', 'Updating...');
	},

	submitFormDetails : function( formValues) {
		// add login user id
		var me = this;
		Ext.Ajax.request({
			url : 'vacationAccrualController/saveVacationAccrual',
			timeout : 360000,
			method : 'POST',
			async: false,
			jsonData : formValues,
			success : function(response) {
				try {
					var record = Ext.decode(response.responseText);
					me.fetchVacationAccrual(record[0].clientId);
					// for (let i = 0; i < record.length; i++ ) {
					// 	me.lookupReference('waitPeriod').setValue(record[i].waitPeriod);
					// 	const accrualModel = Ext.create('CapsPay.model.rules.VacationAccrual');
					// 	Ext.apply(accrualModel.data, record[i]);
					// 	if(record[i].band==1){
					// 		me.lookupReference('Band1Form').loadRecord(accrualModel);
					// 	}else if(record[i].band==2) {
					// 		me.lookupReference('Band2Form').loadRecord(accrualModel);
					// 	}else if(record[i].band==3) {
					// 		me.lookupReference('Band3Form').loadRecord(accrualModel);
					// 	}else if(record[i].band==4) {
					// 		me.lookupReference('Band4Form').loadRecord(accrualModel);
					// 	}
					// }
					if (record != undefined) {
						var eorMsg = 'Details been updated successfully.';
						Ext.Msg.show({
							title : 'Info',
							msg : eorMsg,
							buttons : Ext.Msg.OK,
							icon : Ext.Msg.INFO,
						});
					}
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
	},
	setData : function(band,clientCmb,waitPeriod) {
		band.waitPeriod=parseInt(waitPeriod);
		band.clientId = clientCmb.getValue();
		band.duration=parseInt(band.duration);
		band.accuralHours=parseInt(band.accuralHours);
		band.maxAccuralHours=parseInt(band.maxAccuralHours);
		band.vacationAccuralId=parseInt(band.vacationAccuralId);
	},
	fetchVacationAccrual : function(clientId) {
		var me = this;
		var paramsObject = {
			clientId : clientId
		};
	//	Ext.Ajax.setTimeout(600000);
		Ext.Ajax.request({
			url : 'vacationAccrualController/fetchVacationAccrual',
			timeout : 320000,
			method : 'GET',
			//async: false,
			params : paramsObject,
			success : function(response) {
				try {
					const record = Ext.decode(response.responseText);
					if(record && record.length==0){
						me.lookupReference('waitPeriod').setValue(0);
						const accrualModel = Ext.create('CapsPay.model.rules.VacationAccrual');
						me.lookupReference('Band1Form').loadRecord(accrualModel);
						me.lookupReference('Band2Form').loadRecord(accrualModel);
						me.lookupReference('Band3Form').loadRecord(accrualModel);
						me.lookupReference('Band4Form').loadRecord(accrualModel);
					}
					for (let i = 0; i < record.length; i++ ) {
						me.lookupReference('waitPeriod').setValue(record[i].waitPeriod);
						const accrualModel = Ext.create('CapsPay.model.rules.VacationAccrual');
						Ext.apply(accrualModel.data, record[i]);
						if(record[i].band==1){
							me.lookupReference('Band1Form').loadRecord(accrualModel);
						}else if(record[i].band==2) {
							me.lookupReference('Band2Form').loadRecord(accrualModel);
						}else if(record[i].band==3) {
							me.lookupReference('Band3Form').loadRecord(accrualModel);
						}else if(record[i].band==4) {
							me.lookupReference('Band4Form').loadRecord(accrualModel);
						}
					}
					if (record != undefined) {
						Ext.Msg.show({
							title : 'Info',
							msg : eorMsg,
							buttons : Ext.Msg.OK,
							icon : Ext.Msg.INFO,
						});
					}
				} catch (ex) {
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
	},
	onDeleteBtnClick : function(btn) {
		const me = this;
		const vacation = [];
		this.setformData(vacation);
		for (let i = 0; i < vacation.length; i++) {
			vacation[i].deleted=1;
		}
		me.submitFormDetails(vacation);
		const clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		me.fetchVacationAccrual(clientCmb.getValue());
		me.showProgressWindow('Deleting, please wait...', 'Deleting...');
	},
	setformData: function(vacation) {
		const me = this;
		const clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		const waitPeriod= me.lookupReference('waitPeriod').getValue();
		const band1 = me.lookupReference('Band1Form').getValues();
		me.setData(band1,clientCmb,waitPeriod);
		band1.band=1;
		vacation.push(band1);
		const band2 = me.lookupReference('Band2Form').getValues();
		me.setData(band2,clientCmb,waitPeriod);
		band2.band=2;
		vacation.push(band2);
		const band3 = me.lookupReference('Band3Form').getValues();
		me.setData(band3,clientCmb,waitPeriod);
		band3.band=3;
		vacation.push(band3);
		const band4 = me.lookupReference('Band4Form').getValues();
		me.setData(band4,clientCmb,waitPeriod);
		band4.band=4;
		vacation.push(band4);
	},
	onRefreshBtnClick : function() {
		const me = this;
		const clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		me.fetchVacationAccrual(clientCmb.getValue());
	},
	onClearBtnClick : function() {
		const me = this;
		me.lookupReference('waitPeriod').setValue(0);
		const accrualModel = Ext.create('CapsPay.model.rules.VacationAccrual');
		me.lookupReference('Band1Form').loadRecord(accrualModel);
		me.lookupReference('Band2Form').loadRecord(accrualModel);
		me.lookupReference('Band3Form').loadRecord(accrualModel);
		me.lookupReference('Band4Form').loadRecord(accrualModel);
	},
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			// Getting the current form object
			me.currentForm = me.lookupReference('Band1Form');
			//var eorCombo = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
			// if (!Ext.isEmpty(selectedRecord.get('trainingTrustLimitMetList'))) {
			// 	selectedRecord.data.trainingTrustLimitMet = selectedRecord.get('trainingTrustLimitMetList').split(",");
			// } else {
			// 	selectedRecord.data.trainingTrustLimitMet = null;
			// }
			// if (selectedRecord.get('clientParentId') > 0) {
			// 	me.getClientList(eorCombo.getValue(), '', selectedRecord.get('clientParentId'), true, selectedRecord);
			// } else {
			// 	// populate client combo list
			// 	me.loadDefaultClientParentList();
			// }
			// if (!Permission.isUserAuthorized("ClClient_ProdCo_Update", null)) {
			// 	me.lookupReference('ccProdCoCombo').disable();
			// }
			me.currentForm.loadRecord(selectedRecord);

			// load record in form
			// me.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);
		}
	}
});