Ext.define('CapsPay.util.CommonToolbarFunction', {
	extend : 'Ext.Mixin',

	resetPage : function(currentGrid, currentForm) {
		var me = this;
		// Searching the refresh button
		var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', currentForm)[0];
		// disbale refresh button
		if (refreshBtn != undefined) {
			refreshBtn.disable();
		}
		currentForm.isRefreshing = true;
		// resetting the form on refresh button click
		currentForm.reset();
		// refresh combos in form
		me.refreshAutoLoadCombos();

		// Disabling the buttons like delete and duplicate when list reload
		me.disableButtonsOnListReload(currentForm);
		// clearing the store of grid
		currentGrid.getStore().removeAll();
		// To remove the all filters from grid columns
		if (currentGrid.down('pagingtoolbar') != undefined && (currentGrid.getStore().remoteFilter)) {
			// currentGrid.clearFilters(true);
			if (currentGrid.getStore().remoteFilter && currentGrid.getStore().getFilters().length > 0) {
				currentGrid.getStore().clearFilter();
				if (refreshBtn != undefined) {
					refreshBtn.enable();
				}
			} else {
				// reload the store of grid
				currentGrid.getStore().load(function(records, operation, success) {
					// Hide the progress bar upon success of operation
					// Ext.MessageBox.hide();
					if (success) {
						// enable refresh button
						if (refreshBtn != undefined) {
							refreshBtn.enable();
						}
					}

				});
			}
		} else {
			currentGrid.getStore().clearFilter();
			currentGrid.getStore().load(function(records, operation, success) {
				if (success) {
					// enable refresh button
					if (refreshBtn != undefined) {
						refreshBtn.enable();
					}
				}
			});
		}
		currentForm.isRefreshing = false;
	},

	// code to refresh form combos on refresh button click
	refreshAutoLoadCombos : function(currentForm) {
		var me = this,
		// form = currentForm.getForm(),
		fields = Ext.ComponentQuery.query('combo', me.getView());// form.getFields();
		if (fields.length > 0) {
			fields.forEach(function(component) {
				if (component.xtype == 'combobox' || component.xtype == 'combo') {
					var store = component.store, proxy = store.proxy;
					if (proxy && store.autoLoad == true) {
						store.load();
					}
				}
			});
		}

	},

	// code to refresh form combos on refresh button click
	refreshCombosInView : function() {
		var me = this,
		// form = currentForm.getForm(),
		fields = Ext.ComponentQuery.query('combo', me.getView());// form.getFields();
		if (fields.length > 0) {
			fields.forEach(function(component) {
				if (component.xtype == 'combobox' || component.xtype == 'combo') {
					var store = component.store, proxy = store.proxy;
					if (proxy) {
						store.load();
					}
				}
			});
		}
	},

	// Reseting the form
	onClearBtnClick : function(btn) {
		this.resetFormFields(this.lookupReference(this.getView().formReference));
	},
	// Deleting the form
	onDeleteBtnClick : function(btn) {
		this.currentForm = this.lookupReference(this.getView().formReference);
		this.currentGrid = this.lookupReference(this.getView().gridReference);
		var selectedRecord = this.currentGrid.getSelectionModel().getSelection()[0].data;
		selectedRecord.updateDatetime = null;
		this.deleteFormDetails(this.currentGrid, this.currentForm, selectedRecord);
	},
	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		this.reloadGrid(this.lookupReference(this.getView().gridReference), this.lookupReference(this.getView().formReference));
	},

	onSaveValidateForm : function(btn) {
		var me = this;
		// get the current form
		me.currentForm = me.lookupReference(me.getView().formReference);
		if (me.currentForm != null) { // TODO : Change it
			if (me.currentForm.config.reference == 'projectEmployeeForm') {
				me.currentGrid = me.lookupReference(this.getView().gridReference);
				var recordsLength =  me.currentGrid.getSelectionModel().getSelection().length;
				if (recordsLength == 1) {
					if (me.currentForm.isValid()) {
						return me.onSaveBtnClick(btn);
					} else {
						Helper.showMessage('Warning', "Changes will not be saved until all the required fields are completed!", null, Ext.MessageBox.ALERT);
						return;
					}
				}
				else {
					return me.onSaveBtnClick(btn);
				}
			} else {
				if (me.currentForm.isValid()) {
					return me.onSaveBtnClick(btn);
				} else {
					Helper.showMessage('Warning', "Changes will not be saved until all the required fields are completed!", null, Ext.MessageBox.ALERT);
					return;
				}
			}
		} else {
			return me.onSaveBtnClick(btn);
		}
	},
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		// get the current form
		this.currentForm = this.lookupReference(this.getView().formReference);
		// get the current grid
		this.currentGrid = this.lookupReference(this.getView().gridReference);
		// get the current form values
		var formFieldValues = this.currentForm.getValues();
		var uniqueFieldName = '';
		var uniqueFieldValue = '';
		if (this.currentGrid.modelName != undefined) {
			// create model object
			var modelObj = Ext.create(this.currentGrid.modelName);
			// copy all record data to model object
			Ext.apply(modelObj.data, formFieldValues);
			// get unique field name or Primary field name
			uniqueFieldName = modelObj.getIdProperty();
			uniqueFieldValue = modelObj.get(uniqueFieldName);
		}
		// update the record
		if (uniqueFieldValue != null && uniqueFieldValue != '' && uniqueFieldValue != undefined) {
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true, false);
		} else { // new record saving
			this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false, false);
		}

	},
	// Duplicating the form data
	onDuplicateBtnClick : function(btn) {
		this.currentForm = this.lookupReference(this.getView().formReference);
		this.currentGrid = this.lookupReference(this.getView().gridReference);
		var formFieldValues = this.currentForm.getValues();
		var uniqueFieldName = '';
		if (this.currentGrid.modelName != undefined) {
			// create model object
			var modelObj = Ext.create(this.currentGrid.modelName);
			// copy all record data to model object
			Ext.apply(modelObj.data, formFieldValues);
			// get unique field name or Primary field name
			uniqueFieldName = modelObj.getIdProperty();
		}
		// setting unique field blank to generate new record
		formFieldValues[uniqueFieldName] = "";
		this.addDuplicateRecord(this.currentGrid, this.currentForm, formFieldValues);
	},
	onExportBtnClick : function(btn) {
		// export code will go here
	},
	onImportBtnClick : function(btn) {
		// import code will go here
	},
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			// Getting the current form object
			this.currentForm = this.lookupReference(this.getView().formReference);
			// load record in form
			this.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
		}
	},
	
	onGridRecordSelectKeyboard : function(view, selectedRecord, item, index, event) {
		
	},

	// On Before grid item is clicked. - Refer TimecardController.js for an implementation of the same.
	// This is added to stop the double firing of single click event on the grid item, when doing the dblClick.
	// In this instance onGridRecordSelect fires twice.
	onBeforeGridRecordSelect : function(view, rec, item, index, event) {
		var me = this;

		if (!me.selectedRecordId) {
			me.selectedRecordId = []
		}
		;
	},
	/* common code is used to provide reset functionality in the any form */
	resetFormFields : function(currentForm) {
		// reset the form field
		currentForm.isResetting = true;
		currentForm.reset();
		currentForm.isResetting = false;
		// Disabling the buttons like delete and duplicate when list reload
		this.disableButtonsOnListReload(currentForm);
	},
	// common function to save/update the form
	saveFormDetails : function(currentGrid, currentForm, formFieldValues, isUpdate, isGridListRefresh) {
		// console.log('saveFormDetails');
		formFieldValues.deleted = 0;
		if (!currentForm.isValid()) {
			Helper.showMessage('Warning', "Changes will not be saved until all the required fields are completed!", null, Ext.MessageBox.ALERT);
			return;
		}
		if (isUpdate) {
			// Showing the progress bar
			this.showProgressWindow('Updating, please wait...', 'Updating...');
		} else {
			// Showing the progress bar
			this.showProgressWindow('Saving, please wait...', 'Saving...');
		}
		// code to save record(create/update operation)
		this.submitFormDetails(Helper.CREATE_OPERATION, currentGrid, currentForm, formFieldValues, isGridListRefresh);
	},

	/* common code is used to provide the delete functionality in the any form */
	deleteFormDetails : function(currentGrid, currentForm, formFieldValues) {
		if (!currentForm.isValid()) {
			return;
		}
		formFieldValues.deleted = 1;
		this.showConfirmation('Are you sure you want to delete this row?', 'Confirm', Helper.DELETE_OPERATION, currentGrid, currentForm, formFieldValues, false);

	},

	// Common code to display the confirmation message before submision of form
	showConfirmation : function(confirmationMsg, title, operation, currentGrid, currentForm, formFieldValues, isGridListRefresh) {
		var me = this;
		Ext.Msg.show({
			title : (title != "") ? title : 'Confirm',
			msg : (confirmationMsg != "") ? confirmationMsg : 'Are you sure you want to delete this row?',
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					// Showing the progress bar
					me.showProgressWindow('Updating, please wait...', 'Updating...');
					// submiting the record
					projectEmployeeList = [];
					projectEmployeeList.push(formFieldValues);
					if (currentForm.config.reference == 'projectEmployeeForm') {
						me.submitFormDetails(operation, currentGrid, currentForm, projectEmployeeList, isGridListRefresh);
					} else {
						me.submitFormDetails(operation, currentGrid, currentForm, projectEmployeeList[0], isGridListRefresh);
					}

				} else {
					return;
				}
			}

		});
	},

	/* common code is used to provide the duplicate functionality in the any form */
	addDuplicateRecord : function(currentGrid, currentForm, formFieldValues, isGridListRefresh) {
		// Showing the progress bar
		this.showProgressWindow('Updating, please wait...', 'Updating...');
		// code to save record(create/update operation)
		this.submitFormDetails(Helper.DUPLICATE_OPERATION, currentGrid, currentForm, formFieldValues, isGridListRefresh);
	},

	/* common code is used to provide the refresh ( grid list) functionality in the any form */
	reloadGrid : function(currentGrid, currentForm) { // onRefreshBtnClick
		var me = this;
		/*
		 * //Showing the progress bar this.showProgressWindow('Loading, please wait...', 'Loading...');
		 */
		// Searching the delete button
		var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', currentForm)[0];
		// disbale refresh button
		if (refreshBtn != undefined) {
			refreshBtn.disable();
		}
		// resetting the form on refresh button click
		if (currentForm != null) {
			currentForm.reset();
		}

		// refresh combos in form
		// me.refreshFormCombos(currentForm);

		me.refreshCombosInView();

		// Disabling the buttons like delete and duplicate when list reload
		me.disableButtonsOnListReload(currentForm);
		// clearing the store of grid
		currentGrid.getStore().removeAll();
		// To remove the all filters from grid columns
		if (currentGrid.down('pagingtoolbar') != undefined && (currentGrid.getStore().remoteFilter)) {
			// currentGrid.clearFilters(true);
			if (currentGrid.getStore().remoteFilter && currentGrid.getStore().getFilters().length > 0) {
				currentGrid.getStore().clearFilter();
				if (refreshBtn != undefined) {
					refreshBtn.enable();
				}
			} else {
				// reload the store of grid
				currentGrid.getStore().load(function(records, operation, success) {
					// Hide the progress bar upon success of operation
					// Ext.MessageBox.hide();
					if (success) {
						// enable refresh button
						if (refreshBtn != undefined) {
							refreshBtn.enable();
						}
					}

				});
			}

			/*
			 * currentGrid.getStore().clearFilter(); //reload the store of grid currentGrid.getStore().load(function(records, operation, success) { //Hide the progress bar upon success of operation //Ext.MessageBox.hide(); if(success) { //enable refresh button if(refreshBtn != undefined) {
			 * refreshBtn.enable(); } }
			 * 
			 * });
			 */
		} else {
			currentGrid.getStore().clearFilter();
			currentGrid.getStore().load(function(records, operation, success) {
				if (success) {
					// enable refresh button
					if (refreshBtn != undefined) {
						refreshBtn.enable();
					}
				}
			});
		}

	},

	/* Provide common functionality to enable the delete/duplicate buttons */
	enableButtonsOnRecordSelection : function(currentForm) {
		if (currentForm) {
			// Searching the delete button
			var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', currentForm)[0];
			// Searching the duplicate button
			var duplicateBtn = Ext.ComponentQuery.query('button[text="Duplicate"]', currentForm)[0];
			// Searching the copy button
			var copyBtn = Ext.ComponentQuery.query('button[text="Copy"]', currentForm)[0];
			// Searching the notes button
			var noteBtn = Ext.ComponentQuery.query('button[text="Notes"]', currentForm)[0];
			if (deleteBtn) {
				// enabling delete button
				deleteBtn.setDisabled(false);
			}
			if (duplicateBtn) {
				// enabling duplicate button
				duplicateBtn.setDisabled(false);
			}
			if (copyBtn) {
				// enabling copy button
				copyBtn.setDisabled(false);
			}
			if (noteBtn) {
				// enabling notes button
				noteBtn.setDisabled(false);
			}
		}

	},

	/* Provide common functionality to disable the delete/duplicate buttons on list reload */
	disableButtonsOnListReload : function(currentForm) {
		if (currentForm) {
			// Searching the delete button
			var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', currentForm)[0];
			// Searching the duplicate button
			var duplicateBtn = Ext.ComponentQuery.query('button[text="Duplicate"]', currentForm)[0];
			// Searching the copy button
			var copyBtn = Ext.ComponentQuery.query('button[text="Copy"]', currentForm)[0];
			// Searching the notes button
			var noteBtn = Ext.ComponentQuery.query('button[text="Notes"]', currentForm)[0];
			if (deleteBtn) {
				// Disabling delete button
				deleteBtn.setDisabled(true);
			}
			if (duplicateBtn) {
				// Disabling duplicate button
				duplicateBtn.setDisabled(true);
			}
			if (copyBtn) {
				// Disabling copy button
				copyBtn.setDisabled(true);
			}
			if (noteBtn) {
				// Disabling note button
				noteBtn.setDisabled(true);
			}
		}

	},

	/* function is called to save/delete/update/duplicate the form */
	submitFormDetails : function(operation, currentGrid, currentForm, formValues, isGridListRefresh) {
		// add login user id
		formValues.updateUser = Helper.getLoginUserId();
		var me = this;
		// Validating form data
		if (!currentForm.isValid()) {
			return;
		}
		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url : currentForm.url,
			timeout : 6000000, // 120 seconds
			method : 'POST',
			jsonData : formValues,
			success : function(response) {
				try {
					var record = Ext.decode(response.responseText);
					if (record != undefined) {
						// me.showPageSpecificMessageBasedUponUpdateCount(record);
						if (me.showPageSpecificMessageBasedUponUpdateCount(record)) {
							if (currentGrid.modelName != undefined) {
								if (isGridListRefresh == null || !isGridListRefresh) {
									var modelObj = Ext.create(currentGrid.modelName);
									// copy all record data to model object
									Ext.apply(modelObj.data, record);
									var uniqueFieldNameToSearch = modelObj.getIdProperty();
									var uniqueValueToSearch = modelObj.get(uniqueFieldNameToSearch);
									if (record.updateCount != undefined && record.updateCount >= 0) {
										me.updateStoreRecord(operation, record, currentGrid, currentForm, uniqueFieldNameToSearch, uniqueValueToSearch);
									}
								} else {
									// reload grid data if isGridListRefresh = true
									me.reloadGrid(currentGrid, currentForm);
									// me.lookupReference(me.getView().gridReference).reload();
								}
							} else {
								// Hide the progress bar upon success of operation
								Ext.MessageBox.hide();
							}
						}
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
				} else {
					// Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	updateStoreRecord : function(operation, record, currentGrid, currentForm, fieldName, fieldValue) {
		// resetting the form
		currentForm.reset();
		var gridStore = currentGrid.getStore();
		if (operation == Helper.DELETE_OPERATION) { // To Remove the record from grid store after delete operation success
			var recordIndex = gridStore.findExact(fieldName, fieldValue);
			gridStore.removeAt(recordIndex);
		} else {// To add the record into the grid store after save/update/copy/duplicate operation success in form
			var recordIndex = gridStore.findExact(fieldName, fieldValue);
			if (recordIndex == -1) { // Add new record if record does not exist
				gridStore.add(record);
				recordIndex = gridStore.findExact(fieldName, fieldValue);
				// select record after insertion
				currentGrid.getSelectionModel().select(recordIndex);
			} else { // updating record
				gridStore.removeAt(recordIndex);
				gridStore.insert(recordIndex, record);
				// select record after update
				currentGrid.getSelectionModel().select(recordIndex);
			}

		}

		// Disabling the buttons like delete and duplicate when list reload
		this.disableButtonsOnListReload(currentForm);
		// Hide the progress bar upon success of operation
		Ext.MessageBox.hide();
	},

	showPageSpecificMessageBasedUponUpdateCount : function(record) {
		// Hide the progress bar upon success of operation
		Ext.MessageBox.hide();
		if (record.updateCount != undefined) {
			if (record.updateCount < 0) {
				Helper.showMessage('Error', record.message, null, Ext.MessageBox.ERROR);
				return false;
			} else {
				return true;
			}
		} else {
			return true;
		}

	},

	showProgressWindow : function(msg, progressText) {
		// Progress msg
		Ext.MessageBox.show({
			msg : (msg != "") ? msg : 'Saving, please wait...',
			progressText : progressText,
			width : 300,
			wait : true,
			waitConfig : {
				interval : 200
			}
		});
	},
	onClearFilterBtnClick : function(btn) {
		// Get current grid Object
		var currentGrid = this.lookupReference(this.getView().gridReference);
		// To remove the all filters
		currentGrid.getStore().clearFilter();

		/*
		 * var currentGrid = this.lookupReference(this.getView().gridReference); var len = currentGrid.getVisibleColumns().length; var columns = currentGrid.getVisibleColumns(); // To remove the text from filter for (var i = 0; i < len; i++) { var filter = columns[i].filter; //if (columns[i].xtype !=
		 * 'rownumberer' && filter.inputItem != undefined) { if (columns[i].xtype != 'rownumberer' && columns[i].xtype == 'gridcolumn') {
		 * 
		 * if (filter.type == 'int' || filter.type == 'number' || filter.type == 'float') { //filter.setValue(null); if(filter.filter.eq.getValue() || filter.filter.gt.getValue() || filter.filter.lt.getValue()) { filter.setValue({ eq : null, lt : null, gt : null }); } } else if (filter.type ==
		 * 'date') { if(filter.filter.eq.getValue() || filter.filter.gt.getValue() || filter.filter.lt.getValue()) { filter.setValue({ eq : null, lt : null, gt : null }); } } else if (filter.type == 'boolean' && filter.dataIndex == 'IsActive' && filter.defaultValue) { filter.filter.setValue(true); }
		 * else { filter.filter.setValue(""); }
		 *  } } // To remove the all filters currentGrid.clearFilters(true);
		 */
	}
});