/**
 * Admin's rules - Change Of Day viewmodel
 * 
 * @author svangara
 * 
 */
Ext
		.define(
				'CapsPay.view.rules.changeofday.ChangeOfDayModel',
				{
					extend : 'Ext.app.ViewModel',
					requires : [ 'CapsPay.model.rules.ChangeOfDay',
							'CapsPay.model.rules.ChangeOfDayDetail' ],
					alias : 'viewmodel.rules-changeofday-viewmodel',
					stores : {
						/* ChangeOfDay store declaration */
						changeOfDayList : {
							model : 'CapsPay.model.rules.ChangeOfDay',
							autoLoad : false,
							autoDestroy : true,
							proxy : {
								type : 'ajax',
								url : '',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},

						// for Elapsed Hrs Condition Combo List
						elapsedHrConditionList : {
							fields : [ 'hrsCondition', 'hrsConditionDesc' ],
							data : [
									{
										"hrsCondition" : "Mx",
										"hrsConditionDesc" : "Maximum Hours prior to Change of Time"
									},
									{
										"hrsCondition" : "Mn",
										"hrsConditionDesc" : "Minimum Hours prior to Change of Time"
									}
							// ...
							]
						},
						// for Process Option combo List
						processOptionList : {
							fields : [ 'processOption', 'processOptionDesc' ],
							data : [
									{
										"processOption" : " ",
										"processOptionDesc" : " "
									},
									{
										"processOption" : "PayMin1.5",
										"processOptionDesc" : "Pay Minimum of 1.5X"
									},
									{
										"processOption" : "PayMin2.0",
										"processOptionDesc" : "Pay Minimum of 2X"
									},
									{
										"processOption" : "PayAddlDay",
										"processOptionDesc" : "Pay additional day"
									},
									{
										"processOption" : "DoubleMults",
										"processOptionDesc" : "Double Multipliers on current Day's OT Grid"
									},
									{
										"processOption" : "Day6",
										"processOptionDesc" : "Change OT Grid to Day 6"
									},
									{
										"processOption" : "Day7",
										"processOptionDesc" : "Change OT Grid to Day 7"
									},
									{
										"processOption" : "Day7_Curr",
										"processOptionDesc" : "Change OT Grid to Day 7 for current Day"
									},
									{
										"processOption" : "Holiday",
										"processOptionDesc" : "Change OT Grid to Day H"
									},
									{
										"processOption" : "Default",
										"processOptionDesc" : "Default to next Day's OT Grid"
									},
									{
										"processOption" : "NoPayButGuar",
										"processOptionDesc" : "No Pay but counts towards Weekly Guarantee"
									}
							// ...
							]
						}
					/* declaration end */
					}
				});