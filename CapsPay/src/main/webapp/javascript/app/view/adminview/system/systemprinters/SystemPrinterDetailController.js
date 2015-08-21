/**
 * view controller of system's SystemPrinter view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.systemprinters.SystemPrinterDetailController',
				{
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
						me.lookupReference('officeListComb').setValue(
								store.first().data.id);

					}
				});
