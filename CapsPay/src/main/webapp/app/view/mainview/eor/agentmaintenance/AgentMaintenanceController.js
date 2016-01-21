/**
 * Main -> EOR - Agent Maintenance detail viewController
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.agentmaintenance.AgentMaintenanceController',
				{
					extend : 'Ext.app.ViewController',
					/*
					 * this mixin provides the save/delete/update/clear/refresh
					 * functionality on respective button click
					 */
					mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
					alias : 'controller.main-eor-agentmaintenance-viewctrl',
					requires:['CapsPay.view.common.note.NoteWindow'],
					
					onNotesBtnClick : function(btn){
						var me = this ;
						var agentNoteWindow = Ext.create('CapsPay.view.common.note.NoteWindow');
						var agentNoteController = agentNoteWindow.getController();
						agentNoteController.lookupReference('txtParentKey').setValue(me.lookupReference('txtAgentId').getValue());
						agentNoteController.lookupReference('txtParentTable').setValue('AGENT');
						
						agentNoteController.lookupReference('isShowOnInvoiceColumn').hide();
						agentNoteController.lookupReference('isShowOnInvoiceCb').hide();
						
						var parentKey = me.lookupReference('txtAgentId').getValue();
						var parentTable = 'AGENT';
						var noteStore = agentNoteController.getStore('noteWindowList');
						noteStore.getProxy().setExtraParams({
							'parentKey' : parentKey,
							'parentTable' : parentTable
						});
						noteStore.load();
				    	// pass parent controller to pop up window
						agentNoteController.parentViewController = me;
					},
				});
