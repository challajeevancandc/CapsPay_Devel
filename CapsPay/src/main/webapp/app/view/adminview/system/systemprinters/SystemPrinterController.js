/**
 * view controller of system's SystemPrinter view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.systemprinters.SystemPrinterController', {
					extend : 'Ext.app.ViewController',
					/*
					 * this mixin provides the save/delete/update/clear/refresh
					 * functionality on respective button click
					 */
					mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
					alias : 'controller.system-systemprinter-viewctrl',
					setDefaultOffice : function(store, records, success) {
						// setting the Office COMBO default value
						var me = this;
						me.lookupReference('officeListCombo').setValue(store.first().data.officeId);

					},
					
					/* function to provide the duplicate functionality */
					onDuplicateBtnClick : function(btn) {
						// getting value
						// Getting the form Object
						var printerForm = this.lookupReference('systemPrinterForm').getForm();
						var formValues = printerForm.getValues();
						// setting id field null to insert new record in table
						formValues.printerId = null;
						// code to copy record
						this.addDuplicateRecord(this.lookupReference('systemPrinterGrid'), printerForm, formValues);
					},
					// overriding save functionality
					onSaveBtnClick : function(btn) {
						debugger;
						this.currentForm = this.lookupReference('systemPrinterForm');
						this.currentGrid = this.lookupReference('systemPrinterGrid');
						var officeStore = this.getStore('officeList');
						var office = this.lookupReference('officeListCombo').getValue();
						var officeId = null;
						if (office == undefined || office == null) {
							officeId = this.lookupReference('officeListCombo').setValue(officeStore.first().data.officeId);
						}
						var formFieldValues = this.currentForm.getValues();
						if (office == undefined || office == null) {
							formFieldValues.officeId = officeId.getValue();
						}
						// Mixin - function to save the form
						// update the record
						if (formFieldValues.printerId != null && formFieldValues.printerId != '') {
							this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
						} else { // new record saving
							this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
						}
					}
				});
