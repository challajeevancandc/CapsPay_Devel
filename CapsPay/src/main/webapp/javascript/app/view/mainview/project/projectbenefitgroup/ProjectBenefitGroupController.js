/**
 * view controller of project's ProjectBenefitGroup detail view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectbenefitgroup.ProjectBenefitGroupController',
				{
					extend : 'Ext.app.ViewController',
					/*
					 * this mixin provides the save/delete/update/clear/refresh
					 * functionality on respective button click
					 */
					mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
					alias : 'controller.project-projectbenefitgroup-viewctrl',
					
					onBenefitGroupSelect : function(field, newValue,
							oldValue) {
						this.lookupReference('refDescription').setValue(
								field.getSelectedRecord().get('description'));
					}
				});
