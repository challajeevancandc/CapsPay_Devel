/**
 * Main -> EOR - Invoice detail viewcontroller.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.invoicing.adjustdeductions.AdjustDeductionsController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.main-eor-invoice-adjustdeductions-viewctrl',
	requires : ['CapsPay.model.eor.EorTaxes', 'CapsPay.model.timecard.TimecardDeductionTax'],

	onGridEditorBeforeEdit : function(editor, ctx, eOpts) {
		var me = this;
		me.currentRowIndex = ctx.rowIdx;
		me.currentColIndex = ctx.colIdx;
		var record = ctx.record;
		if (record.get('amount') < 0) {
			return false;
		}
	},

	onEmployeeSelect : function() {
		var me = this;
		if (me.netAmount)
			delete me.netAmount;
		if (me.deductionAmount)
			delete me.deductionAmount;
		me.fetchAdjustTaxesList();
	},

	fetchAdjustTaxesList : function() {
		var me = this;
		var invoiceGroupId = me.lookupReference('postTaxDeductionsInvoiceGroup').getValue();
		var eorEmployeeId = me.lookupReference('cmbEmployee').getValue();
		var eorTaxListStore = me.getStore('eorTaxList');
		eorTaxListStore.getProxy().setExtraParams({
			'invoiceGroupId' : invoiceGroupId,
			'eorEmployeeId' : eorEmployeeId
		});
		eorTaxListStore.load();
		
		var postTaxDeductionListStore = me.getStore('postTaxDeductionsList');
		postTaxDeductionListStore.getProxy().setExtraParams({
			'invoiceGroupId' : invoiceGroupId,
			'eorEmployeeId' : eorEmployeeId
		});
		postTaxDeductionListStore.load(function(records, operation, success) {
			if (success) {
				if (records.length > 0) {
					me.changeNetTotal();
				}
			}
		});
		me.loadAdjustDeductionTaxesNoteList();
	},

	changeNetTotal : function(field, newVal, oldVal) {
		var me = this;
		var postTaxDeductionsListStore = me.getStore('postTaxDeductionsList');
		var recordCount = postTaxDeductionsListStore.getCount();
		var netTotalField = me.lookupReference('postTaxDeductionsNetTotal');
		var deductionAmountField = me.lookupReference('totalDeductionsAmount');
		var currentVal = netTotalField.getValue();
		var currentDeductionVal = deductionAmountField.getValue();

		if (!me.netAmount) {
			me.netAmount = recordCount > 0 ? postTaxDeductionsListStore.getAt(0).get('netAmount') : 0;
		}
		if (!me.deductionAmount) {
			me.deductionAmount = recordCount > 0 ? postTaxDeductionsListStore.getAt(0).get('totalDeductionAmount') : 0;
		}

		var netAmount = me.netAmount;
		var deductionAmount = me.deductionAmount;

//		console.log('Before Calc - netAmount', me.netAmount);
		if (field && newVal >= 0) {
			if (currentVal && currentVal.length > 0) {
				var calcNetAmount = currentVal.split('$').length > 1 ? currentVal.split('$')[1] : "X";
				if (Ext.isNumeric(calcNetAmount)) {
					netAmount = Number.parseFloat(calcNetAmount);
				}
			}
			oldVal = oldVal ? oldVal : 0;
			var calculatedVal = (oldVal - newVal);
			netAmount = netAmount +  Number.parseFloat(calculatedVal.toFixed(2));
			me.netAmount = netAmount;
			
			if (currentDeductionVal && currentDeductionVal.length > 0) {
				var calcDedAmount = currentDeductionVal.split('$').length > 1 ? currentDeductionVal.split('$')[1] : "X";
				if (Ext.isNumeric(calcDedAmount)) {
					deductionAmount = Number.parseFloat(calcDedAmount);
				}
			}
			deductionAmount = deductionAmount - (oldVal - newVal);
			me.deductionAmount = deductionAmount;
		}
		if (netAmount < 0) {
			netTotalField.setValue('US $' + '0.00');
		} else {
			netTotalField.setValue('US $' + Ext.util.Format.number(netAmount, '0.00'));
		}
		if (deductionAmount < 0) {
			deductionAmountField.setValue('US $' + '0.00');
		} else {
			deductionAmountField.setValue('US $' + Ext.util.Format.number(deductionAmount, '0.00'));
		}
//		console.log('After Calc - netAmount', me.netAmount);
	},

	setNetAmountAfterBlur : function(field, e) {
		var me = this;
		var postTaxDeductionsListStore = me.getStore('postTaxDeductionsList');
		var netTotalField = me.lookupReference('postTaxDeductionsNetTotal');
		var currentVal = netTotalField.getValue();
		var deductionAmountField = me.lookupReference('totalDeductionsAmount');
		
		var netAmount = postTaxDeductionsListStore.getCount() > 0 ? postTaxDeductionsListStore.getAt(0).get('netAmount') : 0;
		var deductionAmount = postTaxDeductionsListStore.getCount() > 0 ? postTaxDeductionsListStore.getAt(0).get('totalDeductionAmount') : 0;
		
		if (!me.netAmount) {
			me.netAmount = netAmount;
		}
		if (!me.deductionAmount) {
			me.deductionAmount = deductionAmount;
		}
	},

	loadAdjustDeductionTaxesNoteList : function() {
		var me = this;
		var noteStore = me.getStore('adujustDeductionTaxesNoteList');
		noteStore.getProxy().setExtraParams({
			'parentKey' : me.lookupReference('cmbEmployee').getValue(),
			'parentTable' : 'DEDTX'
		});
		noteStore.load();
	},

	onAddUpdateAdjustDeductionTaxesNoteBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('adjustDeductionTaxesNoteForm');
		me.currentGrid = me.lookupReference('adjustDeductionTaxNoteGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.parentKey = me.lookupReference('cmbEmployee').getValue();
		formFieldValues.parentTable = 'DEDTX';
		if (me.currentForm.isValid()) {
			// update the record
			if (formFieldValues.textId != null && formFieldValues.textId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
			me.lookupReference('deleteAdjustDeductionTaxesNote').setDisabled(true);
		}
	},

	onClearAdjustDeductionTaxesBtnClick : function(btn) {
		var me = this;
		me.lookupReference('adjustDeductionTaxesNoteForm').reset();
	},

	onDeleteAdjustDeductionTaxesNoteBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('adjustDeductionTaxesNoteForm');
		me.currentGrid = me.lookupReference('adjustDeductionTaxNoteGrid');
		var selectedRecord = me.currentGrid.getSelectionModel().getSelection()[0].data;
		selectedRecord.updateDatetime = null;
		me.deleteFormDetails(me.currentGrid, me.currentForm, selectedRecord);
	},

	onAdjustDeductionTaxesNoteSelection : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			// Getting the current form object
			me.currentForm = me.lookupReference('adjustDeductionTaxesNoteForm');
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			me.lookupReference('deleteAdujustTaxesNote').setDisabled(false);
		}
	},

	onSaveBtnClick : function(btn) {
		var me = this;
		var postTaxDeductionListStore = me.getStore('postTaxDeductionsList');
		if (postTaxDeductionListStore.getModifiedRecords().length == 0) {
			Ext.MessageBox.show({
				title : 'Error',
				msg : 'No Taxes have been changed.',
				buttons : Ext.MessageBox.OK,
				animateTarget : btn != null ? btn.el : null,
				icon : Ext.MessageBox.ERROR
			});
			return;
		} else {
			var netTotal = me.netAmount;
			var deductionAmount = me.deductionAmount;
			if (netTotal <= 0 || deductionAmount < 0) {
				Ext.MessageBox.show({
					title : 'Error',
					msg : 'This change would create a Negative Net Total which is not allowed!',
					buttons : Ext.MessageBox.OK,
					animateTarget : btn != null ? btn.el : null,
					icon : Ext.MessageBox.ERROR
				});
				return;
			}
		}
		var modifiedTaxes = [];
		var noOfModifiedTax = postTaxDeductionListStore.getModifiedRecords();
		for (var i = 0; i < noOfModifiedTax.length; i++ ) {
			modifiedTaxes.push(noOfModifiedTax[i].data);
			modifiedTaxes[i].changedAmount = noOfModifiedTax[i].previousValues.amount;
			modifiedTaxes[i].updateDatetime = null;
		}
		var invoiceGroupId = me.lookupReference('postTaxDeductionsInvoiceGroup').getValue();

		var requestObject = {};
		requestObject.invoiceGroupId = invoiceGroupId;
		requestObject.deductionTaxDtoList = modifiedTaxes;

		Ext.Ajax.request({
			url : 'adjustDeductionsController/updatePostTaxDeductions',
			method : 'POST',
			jsonData : requestObject,
			success : function(response) {
				if (me.netAmount)
					delete me.netAmount;
				if (me.deductionAmount)
					delete me.deductionAmount;
				me.reloadGrid(me.lookupReference('postTaxDeductionsListGrid'), me.lookupReference('adjustDeductionsForm'));
			},
			failure : function(response) {
				//console.log('failure');
			}
		});
	},

	resetNetTotal : function(netTotal, totalAmount, isAdjustmentBatch) {
		var me = this;
		me.lookupReference('postTaxDeductionsNetTotal').setValue('US $' + netTotal);
		me.lookupReference('totalDeductionsAmount').setValue('US $' + totalAmount);
	},

	onRefreshBtnClick : function(btn) {
		var me = this;
		var postTaxDeductionListStore = me.getStore('postTaxDeductionsList');
		if (postTaxDeductionListStore.getModifiedRecords().length > 0) {
			Ext.Msg.show({
				title : 'Warn',
				msg : 'Unsaved changes will be lost. Do you wish to proceed?',
				buttons : Ext.Msg.YESNO,
				icon : Ext.Msg.QUESTION,
				fn : function(btn) {
					if (btn == "yes") {
						me.reloadGrid(me.lookupReference('postTaxDeductionsListGrid'), me.lookupReference('adjustDeductionsForm'));
					}
				}
			});
		} else {
			me.reloadGrid(me.lookupReference('postTaxDeductionsListGrid'), me.lookupReference('adjustDeductionsForm'));
		}
	},

	reloadGrid : function(currentGrid, currentForm) {
		var me = this;
		var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', currentForm)[0];
		// disbale refresh button
		if (refreshBtn != undefined) {
			refreshBtn.disable();
		}
		// resetting the form on refresh button click
		currentForm.reset();
		this.disableButtonsOnListReload(currentForm);
		// clearing the store of grid
		currentGrid.getStore().removeAll();
		// To remove the all filters from grid columns
		if (currentGrid.down('pagingtoolbar') != undefined && (currentGrid.getStore().remoteFilter)) {
			// enable refresh button
			if (refreshBtn != undefined) {
				refreshBtn.enable();
			}
			// Hide the progress bar upon success of operation
		} else {
			// reload the store of grid
			currentGrid.getStore().load(function() {
				// enable refresh button
				if (refreshBtn != undefined) {
					refreshBtn.enable();
				}
				if (me.netAmount) {
					delete me.netAmount;
				}
				if (me.deductionAmount) {
					delete me.deductionAmount;
				}
				me.changeNetTotal();
			});
		}
	},

	ssnRenderer : function(value, metaData) {
		if (Ext.isEmpty(value))
			return "";
		if (value != null && value.length == 9) {
			value = value.substring(0, 3) + "-" + value.substring(3, 5) + "-" + value.substring(5);
		}
		return value;
	}
});
