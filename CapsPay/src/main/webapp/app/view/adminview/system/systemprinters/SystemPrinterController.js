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
					}
				});
