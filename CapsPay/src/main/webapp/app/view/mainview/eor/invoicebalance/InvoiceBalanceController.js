/**
 * Main's EOR - InvoiceBalance view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.invoicebalance.InvoiceBalanceController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.eor-invoicebalance-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],

	initViewModel : function(viewModel) {
		var me = this;
		if (!Permission.getIsMasterAdmin() && !(Permission.isUserAuthorized('InvoiceBalance_AR', null))) {
			me.lookupReference('invoiceSavebtn').disable();
		}
	},
	onInvoiceClearBtnClick : function() {
		var me = this;
		me.lookupReference('invoiceBalanceForm').reset();
		me.lookupReference('invoiceSavebtn').disable();
	},
	onEnterClick : function(button, e, options) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			me.onInvoiceSearchBtnClick();
		}
	},
	onInvoiceSearchBtnClick : function() {
		var me = this;
		var invoiceNumber = me.lookupReference('invoiceNumber').getValue();
		if (!Ext.isEmpty(invoiceNumber)) {
			var paramsObject = {
				invoiceNumber : invoiceNumber
			};
			Ext.Ajax.request({
				url : 'invoiceBalanceController/getInvoiceBalance',
				timeout : 360000,
				method : 'GET',
				params : paramsObject,
				success : function(response) {
					try {
						var result = Ext.decode(response.responseText);
						var invoiceBalanceForm = me.lookupReference('invoiceBalanceForm');
						invoiceBalanceForm.reset();
						me.lookupReference('invoiceNumber').setValue(invoiceNumber);
						me.lookupReference('invoiceSavebtn').disable();
						if (result.length > 0) {
							result[0].updatedOn = Ext.util.Format.date(new Date(result[0].updatedOn), Helper.getDefaultDateTimeFormat());
							result[0].paymentDueOn = Ext.util.Format.date(new Date(result[0].paymentDueOn), Helper.getDefaultDateFormat());
							if (Ext.isEmpty(result[0].paymentRecordAmount)) {
								result[0].paymentRecordAmount = 0;
							}
							var invoiceBalanceRecord = Ext.create('CapsPay.model.eor.InvoiceBalance', {});
							Ext.apply(invoiceBalanceRecord.data, result[0]);
							invoiceBalanceForm.loadRecord(invoiceBalanceRecord);
							Ext.MessageBox.hide();
							if (Permission.getIsMasterAdmin() || (Permission.isUserAuthorized('InvoiceBalance_AR', null))) {
								me.lookupReference('invoiceSavebtn').enable();
							}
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

	onInvoiceSaveBtnClick : function() {
		var me = this;
		var invoiceBalanceForm = me.lookupReference('invoiceBalanceForm');
		var formValues = invoiceBalanceForm.getValues();
		delete formValues.invoiceNumber;
		me.currentForm = me.lookupReference('invoiceBalanceForm');
		me.submitFormDetails(me.currentForm, formValues);
		me.showProgressWindow('Updating, please wait...', 'Updating...');
	},

	submitFormDetails : function(currentForm, formValues) {
		// add login user id
		formValues.updatedBy = Helper.getLoginUserId();
		var me = this;
		// Validating form data
		if (!currentForm.isValid()) {
			return;
		}
		Ext.Ajax.request({
			url : currentForm.url,
			timeout : 360000,
			method : 'POST',
			jsonData : formValues,
			success : function(response) {
				try {
					var record = Ext.decode(response.responseText);
					if (record != undefined) {
						/*me.onInvoiceSearchBtnClick();*/
						var eorMsg = 'Invoice Balance has been updated successfully.';
						Ext.Msg.show({
							title : 'Info',
							msg : eorMsg,
							buttons : Ext.Msg.OK,
							icon : Ext.Msg.INFO,
							/*
							#18099-retain form values after inovice balance update
							fn : function(btn) {
								if (btn === 'ok') {
									me.onInvoiceClearBtnClick();
								}
							}*/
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
	}
});