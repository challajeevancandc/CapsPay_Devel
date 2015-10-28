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
					requires:['CapsPay.view.mainview.batch.timecards.NoteWin'],
					onNotesBtnClick : function(btn){
						// open Notes Window
						Ext.create('CapsPay.view.mainview.batch.timecards.NoteWin');
					}
				});
