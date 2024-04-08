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
		var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', me.currentForm)[0];
		if (deleteBtn) {
			deleteBtn.setDisabled(false);
		}
		me.fetchVacationAccrual(clientCmb.getValue());
	},
	onSaveBtnClick : function() {
		const me = this;
		const accrualModel = Ext.create('CapsPay.model.rules.VacationAccrual');
		me.setformData(accrualModel);
		accrualModel.isDeleted=0;
		 me.submitFormDetails(accrualModel);
		Helper.showProgressWin('Updating, please wait...', 'Updating...');
	},

	submitFormDetails : function( formValues) {
		var me = this;
		Ext.Ajax.request({
			url : 'vacationAccrualController/saveVacationAccrual',
			timeout : 360000,
			method : 'POST',
			async: false,
			jsonData : formValues,
			success : function(response) {
				try {
					var result = Ext.decode(response.responseText);
					me.fetchVacationAccrual(result.clientId);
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
	fetchVacationAccrual : function(clientId) {
		var me = this;
	    Helper.showProgressWin('Loading, please wait...', 'Loading..');
		var paramsObject = {
			clientId : clientId
		};
		Ext.Ajax.request({
			url : 'vacationAccrualController/fetchVacationAccrual',
			timeout : 320000,
			method : 'GET',
			params : paramsObject,
			success : function(response) {
				try {
					if(response.responseText){
						const record = Ext.decode(response.responseText);
						if (record!= undefined) {
							const accrualModel1 = Ext.create('CapsPay.model.rules.VacationAccrual');
							me.lookupReference('waitPeriod').setValue(record.waitPeriod);
							Ext.apply(accrualModel1.data, record);
							me.lookupReference('Band1Form').loadRecord(accrualModel1);
							me.lookupReference('Band2Form').loadRecord(accrualModel1);
							me.lookupReference('Band3Form').loadRecord(accrualModel1);
							me.lookupReference('Band4Form').loadRecord(accrualModel1);
							if (record != undefined) {
								Ext.Msg.show({
									title : 'Info',
									msg : 'Data loaded successfully.',
									buttons : Ext.Msg.OK,
									icon : Ext.Msg.INFO,
								});
							}
						}
					}else {
							me.lookupReference('waitPeriod').setValue(0);
							const accrualModel = Ext.create('CapsPay.model.rules.VacationAccrual');
							me.lookupReference('Band1Form').loadRecord(accrualModel);
							me.lookupReference('Band2Form').loadRecord(accrualModel);
							me.lookupReference('Band3Form').loadRecord(accrualModel);
							me.lookupReference('Band4Form').loadRecord(accrualModel);
						Ext.Msg.show({
							title : 'Info',
							msg : 'No data found.',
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
		const accrualModel = Ext.create('CapsPay.model.rules.VacationAccrual');
		me.setformData(accrualModel);
		accrualModel.isDeleted=1;
		me.submitFormDetails(accrualModel);
	},
	setformData: function(accrualModel) {
		const me = this;
		const clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		const waitPeriod= me.lookupReference('waitPeriod').getValue();
		const band1 = me.lookupReference('Band1Form').getValues();
		const band2 = me.lookupReference('Band2Form').getValues();
		const band3 = me.lookupReference('Band3Form').getValues();
		const band4 = me.lookupReference('Band4Form').getValues();
		if(accrualModel!=undefined){
			accrualModel.clientId = clientCmb.getValue();
			accrualModel.waitPeriod = waitPeriod;
			accrualModel.band1Duration = parseInt(band1.band1Duration);
			accrualModel.band1AccrualHours = parseInt(band1.band1AccrualHours);
			accrualModel.band1MaxAccrualHours = parseInt(band1.band1MaxAccrualHours);
			accrualModel.band2Duration = parseInt(band2.band2Duration);
			accrualModel.band2AccrualHours = parseInt(band2.band2AccrualHours);
			accrualModel.band2MaxAccrualHours = parseInt(band2.band2MaxAccrualHours);
			accrualModel.band3Duration = parseInt(band3.band3Duration);
			accrualModel.band3AccrualHours = parseInt(band3.band3AccrualHours);
			accrualModel.band3MaxAccrualHours = parseInt(band3.band3MaxAccrualHours);
			accrualModel.band4Duration = parseInt(band4.band4Duration);
			accrualModel.band4AccrualHours = parseInt(band4.band4AccrualHours);
			accrualModel.band4MaxAccrualHours = parseInt(band4.band4MaxAccrualHours);
			accrualModel.vacationAccrualId = parseInt(band1.vacationAccrualId);
		}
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
	}
});