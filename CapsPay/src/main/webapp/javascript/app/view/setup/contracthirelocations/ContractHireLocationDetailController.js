/**
 * set up contract hire locations detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.contracthirelocations.ContractHireLocationDetailController',
				{
					extend : 'Ext.app.ViewController',
					alias : 'controller.setup-contracthirelocationsdetail-viewctrl',
					/*
					 * this mixin provides the save/delete/update/clear/refresh
					 * functionality on respective button click
					 */
					mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
					onHireLocationNameSelect : function(field, newValue,
							oldValue) {
						this.lookupReference('hireLocationCode').setValue(
								field.getValue());
					}

				});
