/**
 * Main -> EOR - Invoice detail viewcontroller.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.invoicing.adjusttaxes.EorTaxesController',
{
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.main-eor-invoice-adjusttaxes-eortaxes-viewctrl',
	requires : [ 'CapsPay.model.eor.EorTaxes' ],
		
	onGridEditorBeforeEdit : function(editor, ctx, eOpts) {
		var me = this;
		me.currentRowIndex = ctx.rowIdx;
		me.currentColIndex = ctx.colIdx;
		if (ctx.record.getData().isOkToUpdate == 0) {
			return false;
		}		
	},
	
	onEmployeeSelect : function(){
		var me = this;
		me.fetchAdujustTaxesList();
	},
	
	fetchAdujustTaxesList : function() {
		var me = this;
		var invoiceGroupId = me.lookupReference('eorTaxesInvoiceGroup').getValue();
		var eorEmployeeId = me.lookupReference('cmbEmployee').getValue();
		var eorTaxListStore = me.getStore('eorTaxList');
		eorTaxListStore.getProxy().setExtraParams({
								'invoiceGroupId' : invoiceGroupId,
								'eorEmployeeId' : eorEmployeeId					
							});
		eorTaxListStore.load(function(records,operation,success) {
			if (success) {
				if (records.length > 0) {
	    			var totalAmount = null;
	    			var amountCalculatedOn = null;
		            for(var i =0 ; i < eorTaxListStore.getCount() ; i++) {
		                if (eorTaxListStore.getAt(i).data.amount) {
		                	totalAmount += eorTaxListStore.getAt(i).data.amount;
		                }
		                if (eorTaxListStore.getAt(i).data.amountCalculatedOn != 0) {
							amountCalculatedOn = eorTaxListStore.getAt(i).data.amountCalculatedOn;
		                }
		            }	
		            var netTotal = amountCalculatedOn - totalAmount;
		           // me.resetNetTotal(eorTaxListStore.getAt(i).data.isAdjustmentBatch);
		            me.lookupReference('eorTaxesNetTotal').setValue('US$'+Ext.util.Format.number(netTotal, '0.00'));
				}
			}
		});
		me.loadAdujustTaxesNoteList();
		
	},

	changeNetTotal : function () {
		var me = this;
		var eorTaxListStore = me.getStore('eorTaxList');
		var totalAmount = null;
		var amountCalculatedOn = null;
		for (var i = 0; i < eorTaxListStore.getCount(); i++) {
			if (eorTaxListStore.getAt(i).data.amount) {
            	totalAmount += eorTaxListStore.getAt(i).data.amount;
            }
			if (eorTaxListStore.getAt(i).data.amountCalculatedOn != 0) {
				amountCalculatedOn = eorTaxListStore.getAt(i).data.amountCalculatedOn;
            }
		}
		var netTotal = Ext.util.Format.number(amountCalculatedOn - totalAmount, '0.00');
		if (netTotal < 0) {
			Helper.showMessage('ERROR','This change would create a Negative Net Total which is not allowed!',null,Ext.MessageBox.ERROR);
			return;
		} else {
			me.lookupReference('eorTaxesNetTotal').setValue('US$'+netTotal);
		}
        
	},
	
	loadAdujustTaxesNoteList : function() {
		var me = this;
		var EorEmployeeDataNoteStore = me.getStore('adujustTaxesNoteList');
		EorEmployeeDataNoteStore.getProxy().setExtraParams({
			'parentKey' : me.lookupReference('cmbEmployee').getValue(),
			'parentTable' : 'EORTX'
		});
		EorEmployeeDataNoteStore.load();
	},
	
	onAddUpdateAdujustTaxesNoteBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('adujustTaxesNoteForm');
		me.currentGrid = me.lookupReference('adujustTaxesNoteGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.parentKey = me.lookupReference('cmbEmployee').getValue();
		formFieldValues.parentTable = 'EORTX';
		if (me.currentForm.isValid()) {
			// update the record
			if (formFieldValues.textId != null && formFieldValues.textId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid,me.currentForm, formFieldValues, false);
			}
			me.lookupReference('deleteAdujustTaxesNote').setDisabled(true);
		}
	},
	
	onClearAdujustTaxesBtnClick : function(btn) {
		var me = this;
		me.lookupReference('adujustTaxesNoteForm').reset();
	},
	
	onDeleteAdujustTaxesNoteBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('adujustTaxesNoteForm');
		me.currentGrid = me.lookupReference('adujustTaxesNoteGrid');
		var selectedRecord  = me.currentGrid.getSelectionModel().getSelection()[0].data;
		selectedRecord.updateDatetime = null;
		me.deleteFormDetails(me.currentGrid, me.currentForm, selectedRecord);
	},
	
	onAdujustTaxesNoteSelection : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			//Getting the current form object
			me.currentForm = me.lookupReference('adujustTaxesNoteForm');
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			me.lookupReference('deleteAdujustTaxesNote').setDisabled(false);
		}
	},
	
	onSaveBtnClick : function(btn) {
	    var me = this;
		var eorTaxListStore = me.getStore('eorTaxList');		
		if(eorTaxListStore.getModifiedRecords().length == 0) {
			Ext.MessageBox.show({
				title : 'Error',
				msg :'No Taxes have been changed.',
				buttons : Ext.MessageBox.OK,
				animateTarget : btn != null ? btn.el : null,
				icon : Ext.MessageBox.ERROR
			});
			return ;
		} else {
			var totalAmount = null;
			var amountCalculatedOn = null;
			for (var i = 0; i < eorTaxListStore.getCount(); i++) {
				if (eorTaxListStore.getAt(i).data.amount) {
	            	totalAmount += eorTaxListStore.getAt(i).data.amount;
	            }
				if (eorTaxListStore.getAt(i).data.amountCalculatedOn != 0) {
					amountCalculatedOn = eorTaxListStore.getAt(i).data.amountCalculatedOn;
	            }
			}
			var netTotal = Ext.util.Format.number(amountCalculatedOn - totalAmount, '0.00');
			if (netTotal < 0) {
				Ext.MessageBox.show({
					title : 'Error',
					msg :'No Taxes have been changed.',
					buttons : Ext.MessageBox.OK,
					animateTarget : btn != null ? btn.el : null,
					icon : Ext.MessageBox.ERROR
				});
				return ;
			}
		}
		var modifiedTaxes = [];
		var noOfModifiedTax = eorTaxListStore.getModifiedRecords();
		for(var i = 0; i < noOfModifiedTax.length; i++) {
			modifiedTaxes.push(noOfModifiedTax[i].data);
			modifiedTaxes[i].changedAmount = noOfModifiedTax[i].previousValues.amount;
			modifiedTaxes[i].updateDatetime = null;
		}
		var invoiceGroupId = me.lookupReference('eorTaxesInvoiceGroup').getValue();
		
		var requestObject = {};
		requestObject.invoiceGroupId = invoiceGroupId;
		requestObject.eorTaxDtoList = modifiedTaxes;
		
		Ext.Ajax.request({
		    url: 'adjustTaxesController/updateEorTaxes',
		    method: 'POST',  
		    jsonData: requestObject,
		    success: function(response) {
		    	me.reloadGrid(me.lookupReference('eorTaxesListGrid'), me.lookupReference('eorTaxesForm'));
		    },                                    
		    failure: function(response) {
		    	console.log('failure');
		    }
		});
		
		
				
	},

	resetNetTotal : function(netTotal, recoupTotal, isAdjustmentBatch) {
		var me = this;
		
		if (isAdjustmentBatch == 1) {
			me.lookupReference('eorTaxesRecoupTotal').show();
		} else {
			me.lookupReference('eorTaxesRecoupTotal').hide();
			recoupTotal = 0;
		}
		/*
		var netTotalNum = netTotal;
		var recoupTotalNum = recoupTotal;*/

		me.lookupReference('eorTaxesNetTotal').setValue('US$'+netTotal);
		me.lookupReference('eorTaxesRecoupTotal').setValue('US$'+recoupTotal);
	},
	
	saveTaxes : function(params,  url) {
		Ext.Ajax.request({
			url : url,
			timeout: 360000,
			method : 'POST',
			params : params,
			success : function(response) {
				try {
					var record = Ext.decode(response.responseText);
					if (record != undefined) {}
				} catch (ex) {
					//Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);

				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},
	
	onRefreshBtnClick : function(btn) {
		var me = this;
		var eorTaxListStore = me.getStore('eorTaxList');		
		if(eorTaxListStore.getModifiedRecords().length > 0) {
			Ext.Msg.show({
				title : 'Warn',
				msg : 'Unsaved changes will be lost. Do you wish to proceed?',
				buttons : Ext.Msg.YESNO,
				icon : Ext.Msg.QUESTION,
				fn : function(btn) {
					if(btn == "yes") {
						me.reloadGrid(me.lookupReference('eorTaxesListGrid'),	me.lookupReference('eorTaxesForm'));
						//me.lookupReference('cmbEmployee').reset();
						
					}
				}

			});
		} else {
			me.reloadGrid(me.lookupReference('eorTaxesListGrid'),	me.lookupReference('eorTaxesForm'));
			//me.lookupReference('cmbEmployee').reset();
		}
	},
	
	reloadGrid : function(currentGrid, currentForm) { //onRefreshBtnClick
		/*//Showing the progress bar
		this.showProgressWindow('Loading, please wait...', 'Loading...');*/
		var me = this;
		var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', currentForm)[0];
		//disbale refresh button
		if(refreshBtn != undefined) {
			refreshBtn.disable();
		}
		//resetting the form on refresh button click
		currentForm.reset();
		this.disableButtonsOnListReload(currentForm);
		// clearing the store of grid
		currentGrid.getStore().removeAll();
		// To remove the all filters from grid columns
		if(currentGrid.down('pagingtoolbar') != undefined && (currentGrid.getStore().remoteFilter)) {
			//currentGrid.clearFilters(true);
			//enable refresh button
			if(refreshBtn != undefined) {
				refreshBtn.enable();
			}
			//Hide the progress bar upon success of operation
		} else {
			//currentGrid.clearFilters(true);
			//reload the store of grid
			currentGrid.getStore().load(function() {
				//enable refresh button
				if(refreshBtn != undefined) {
					refreshBtn.enable();
				}
				me.changeNetTotal();
			});
		}
		
	},
	
	ssnRenderer :  function(value, metaData) {
		if(Ext.isEmpty(value)) return "";
		if (value != null && value.length == 9) {
			value = value.substring(0,3)+"-"+value.substring(3,5)+"-"+value.substring(5);
		}
		return value;
	}
		

});
