/*
 * Crew Timecard  viewController
 * @author kshahu
 * */

Ext.define('CapsPay.view.timecard.crewtimecard.CrewTimecardController',{
					extend : 'Ext.app.ViewController',
					alias : 'controller.crewtimecard-viewctrl',
					requires : ['Ext.data.Store'],          
					currentClientData : null,
					currentProjectData : null,
					loginData : null,
					hourcardHeaderDetail : null,
					modifiedRecords : [],
					isNew : false,
					isEnableFringes : false,
					payTypeInformation : null,
					timecardHeaderId : null
					
					
					
				});
