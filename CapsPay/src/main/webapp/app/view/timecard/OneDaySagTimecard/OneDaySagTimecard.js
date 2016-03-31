/**
 * one day sag timecard view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.timecard.OneDaySagTimecard.OneDaySagTimecard', {
					extend : 'Ext.form.Panel',
					xtype : 'onedaysagtimecard',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.timecard.OneDaySagTimecard.OneDaySagTimecardController',
							'CapsPay.view.timecard.OneDaySagTimecard.OneDaySagTimecardModel'],
					controller : 'onedaysagtimecard-viewctrl',
					viewModel : {
						type : 'onedaysagtimecard-viewmodel'
					},
					scrollable : true,
					
					items : [{
						xtype : 'form',
						frame : true,
						width : 892,
						layout: {
					        type: 'vbox'
					},
					
					tbar : [{
						xtype : 'textfield',
						fieldLabel : 'Enter SSN',
						margin : '0 0 0 10',
						reference : 'txtSSN',
						width : 180,
						labelWidth : 70,
						maskType: 'ssn',
						maskRe: /[+0-9]/,
						listeners : {
							specialkey : 'onEnterKeyPressed'
						}
					}, {
						xtype : 'button',
						text : 'lookup',
						margin : '0 0 0 10',
						listeners : {
							click : 'onLookUpBtnClick'
						}
					}],
					
					items : [
					         {
					        	 xtype : 'fieldset',
					        	 width : '100%',
					        	 title : 'Employee Information',
					        	 layout : {
					        		 type : 'vbox',
					        		 align : 'stretch',
					        		 pack : 'start'
					        	 },
					        	 items : [					         
									         {
													xtype : 'fieldcontainer',
													flex : 1,
													defaults : {
													    labelSeparator : '',
													    labelAlign : 'top',
													    margin : '0 0 0 10'
													},
													layout : 'hbox',
													items : [{
														xtype : 'displayfield',
														name : 'lastName',
														width : 100,
														fieldLabel : 'Last Name'
													},{
														xtype : 'displayfield',
														name : 'firstName',
														width : 100,
														fieldLabel : 'First Name'
													},{
														xtype : 'displayfield',
														name : 'productionTitle',
														width : 310,
														fieldLabel : 'Production Title'
													},{
														xtype : 'displayfield',
														name : 'basicWageRate',
														width : 150,
														fieldLabel : 'Basic Wage Rate'
													}]
												}, {
													xtype : 'fieldcontainer',
													defaults : {
													    labelSeparator : '',
													    labelAlign : 'top',
													    margin : '0 0 0 10'
													},
													layout : 'hbox',
													items : [{
														xtype : 'displayfield',
														name : 'ssn',
														width : 100,
														fieldLabel : 'SSN'
													},{
														xtype : 'textfield',
														name : 'voucherNumber',
														width : 100,
														fieldLabel : 'Voucher Number'
													},{
														xtype : 'combo',
														name : 'unionId',
														width : 100,
														bind : {
															store : '{unionLocalComboList}'
														},
														queryMode : 'local',
														valueField : 'unionId',
														displayField : 'unionId',
														fieldLabel : 'Union Local'
													}, {
														xtype : 'combo',
														name : 'contractUnionScheduleId',
														width : 200,
														bind : {
															store : '{unionLocalComboList}'
														},
														queryMode : 'local',
														valueField : 'contractUnionScheduleId',
														displayField : 'description',
														fieldLabel : 'Job Title'
													},{
														xtype : 'customnumberfield',
														name : 'dailyPay',
														width : 60,
														fieldLabel : 'Daily Pay'
													},{
														xtype : 'customnumberfield',
														name : 'dailyPayHours',
														margin : '0 0 0 0',
														width : 50,
														fieldLabel : '/ Hours'
													}]
												}]
					         },
					         {
					        	 xtype : 'fieldset',
					        	 title : 'Day Information',
					        	 layout : 'vbox',
					        	 items : [{
										xtype : 'fieldcontainer',
										layout : 'hbox',
										defaults : {
										    labelSeparator : '',
										    labelAlign : 'top'//,
										    //margin : '0 0 0 10'
										},
										items : [{
											xtype : 'fieldset',
											defaults : {
											    labelSeparator : '',
											    labelAlign : 'top',
											    margin : '0 0 0 5'
											},
											title : 'Meal 1',
											layout : 'hbox',
											items : [{
												xtype : 'customnumberfield',
												name : 'meal1Start',
												width : 50,
												fieldLabel : 'Start'
											},{
												xtype : 'customnumberfield',
												name : 'meal1Finish',
												width : 50,
												fieldLabel : 'Finish'
											},{
												xtype : 'checkbox',
												name : 'meal1Grace',
												width : 50,
												fieldLabel : 'Grace'
											}]
										} ,{
											xtype : 'fieldset',
											title : 'Meal 2',
											layout : 'hbox',
											defaults : {
											    labelSeparator : '',
											    labelAlign : 'top',
											    margin : '0 0 0 5'
											},
											items : [{
												xtype : 'customnumberfield',
												name : 'meal2Start',
												width : 50,
												fieldLabel : 'Start'
											},{
												xtype : 'customnumberfield',
												name : 'meal2Finish',
												width : 50,
												fieldLabel : 'Finish'
											},{
												xtype : 'checkbox',
												name : 'meal2Wrap',
												width : 50,
												fieldLabel : 'Wrap'
											}]
										},  {
											xtype : 'fieldset',
											title : 'Travel before work',
											layout : 'hbox',
											defaults : {
											    labelSeparator : '',
											    labelAlign : 'top'
											},
											items : [{
												xtype : 'customnumberfield',
												name : 'travelStartBeforeWork',
												width : 50,
												fieldLabel : 'Start'
											},{
												xtype : 'customnumberfield',
												name : 'travelFinishBeforeWork',
												width : 50,
												margin : '0 0 0 5',
												fieldLabel : 'Finish'
											}]
										}, {
											xtype : 'fieldset',
											title : 'Travel after work',
											layout : 'hbox',
											//bodyStyle : 'background : #F6F6F6',
											defaults : {
											    labelSeparator : '',
											    labelAlign : 'top'//,
											   // margin : '0 0 0 5'
											},
											items : [{
												xtype : 'customnumberfield',
												name : 'travelStartAfterWork',
												width : 50,
												fieldLabel : 'Start'
											},{
												xtype : 'customnumberfield',
												name : 'travelFinishAfterWork',
												width : 50,
												margin : '0 0 0 5',
												fieldLabel : 'Finish'
											}]
										}]
									}, {
										xtype : 'fieldcontainer', 
										layout : 'hbox',
										defaults : {
										    labelSeparator : '',
										    labelAlign : 'top'
										},
										items : [{
											xtype : 'datefield',
											fieldLabel : 'Date',
											width : 100,
											name : 'date'
											
										},{
											xtype : 'checkbox',
											fieldLabel : 'Hol',
											width : 20,
											margin : '0 0 0 5',
											name : 'isHoliday'
										},{
											xtype : 'displayfield',
											fieldLabel : 'Work Loc',
											margin : '0 0 0 15',
											width : 150,
											name : 'workLocation'
										},{
											xtype : 'checkbox',
											name : 'isNdb',
											width : 30,
											fieldLabel : 'NDB'
										},{
											xtype : 'customnumberfield',
											name : 'ndbStart',
											width : 50,
											margin : '0 0 0 5',
											fieldLabel : 'Start'
										},{
											xtype : 'customnumberfield',
											name : 'ndbEnd',
											width : 50,
											margin : '0 0 0 5',
											fieldLabel : 'End'
										},{
											xtype : 'customnumberfield',
											name : 'startingTime',
											width : 80,
											margin : '0 0 0 5',
											fieldLabel : 'Starting Time'
										},{
											xtype : 'customnumberfield',
											name : 'dismissalTime',
											width : 100,
											margin : '0 0 0 5',
											fieldLabel : 'Dismissal Time'
										}]
									}, {
										xtype : 'fieldcontainer', 
										layout : 'hbox',
										defaults : {
										    labelSeparator : '',
										    labelAlign : 'top'
										},
										items : [{
											xtype : 'customnumberfield',
											fieldLabel : 'Wardrobe',
											width : 70,
											name : 'wardrobe'
											
										},{
											xtype : 'fieldcontainer',
											fieldLabel : 'Mileage',
											labelAlign : 'left',
											layout : 'hbox',
											width : 160,
											margin : '0 0 0 5',
											labelWidth : 50,
											labelStyle : 'vertical-align: bottom;',
											//bodyStyle : 'background : #F6F6F6',
											defaults : {
											    labelSeparator : '',
											    labelAlign : 'top'//,
											   // margin : '0 0 0 5'
											},
											items : [{
												xtype : 'customnumberfield',
												name : 'miles',
												width : 50,
												fieldLabel : 'Miles'
											},{
												xtype : 'customnumberfield',
												name : 'milesExpense',
												margin : '0 0 0 5',
												width : 50,
												fieldLabel : '$'
											}]
										},{
											xtype : 'fieldcontainer',
											fieldLabel : 'Auto',
											labelAlign : 'left',
											layout : 'hbox',
											width : 160,
											margin : '0 0 0 5',
											labelWidth : 30,
											labelStyle : 'vertical-align: bottom;',
											//bodyStyle : 'background : #F6F6F6',
											defaults : {
											    labelSeparator : '',
											    labelAlign : 'top'//,
											   // margin : '0 0 0 5'
											},
											items : [{
												xtype : 'checkbox',
												name : 'isScale',
												width : 40,
												margin : '0 0 0 5',
												fieldLabel : 'Scale'
											},{
												xtype : 'customnumberfield',
												name : 'scale',
												margin : '0 0 0 5',
												width : 50,
												fieldLabel : '$'
											}]
										},{
											xtype : 'fieldcontainer',
											//title : 'Auto',
											layout : 'hbox',
											width : 280,
											margin : '0 0 0 5',
											//bodyStyle : 'background : #F6F6F6',
											defaults : {
											    labelSeparator : '',
											    labelAlign : 'top'//,
											   // margin : '0 0 0 5'
											},
											items : [{
												xtype : 'checkbox',
												name : 'isWet',
												width : 40,
												fieldLabel : 'Wet'
											},{
												xtype : 'checkbox',
												name : 'isDust',
												width : 40,
												fieldLabel : 'Dust'
											},{
												xtype : 'checkbox',
												name : 'isSmoke',
												width : 50,
												fieldLabel : 'Smoke'
											},{
												xtype : 'checkbox',
												name : 'isSnow',
												width : 40,
												fieldLabel : 'Snow'
											},{
												xtype : 'checkbox',
												name : 'isWig',
												width : 40,
												fieldLabel : 'Wig'
											},{
												xtype : 'checkbox',
												name : 'isMakeUp',
												width : 50,
												fieldLabel : 'Make-up'
											}]
										},{
											xtype : 'customnumberfield',
											name : 'bump',
											width : 50,
											fieldLabel : 'Bump'
										},{
											xtype : 'customnumberfield',
											name : 'allowance',
											width : 60,
											margin : '0 0 0 5',
											fieldLabel : 'Allowance'
										}]
									},{
										xtype : 'fieldcontainer', 
										layout : 'hbox',
										defaults : {
										    labelSeparator : '',
										    labelAlign : 'top'
										},
										items : [{
											xtype : 'customnumberfield',
											fieldLabel : 'Props',
											width : 100,
											name : 'Props'
											
										},{
											xtype : 'combo',
											fieldLabel : 'Status',
											width : 150,
											margin : '0 0 0 5',
											name : 'workStatus'
										},{
											xtype : 'customnumberfield',
											fieldLabel : 'Adjustment',
											width : 100,
											margin : '0 0 0 5',
											name : 'adjustment'
										}]
									},{
										xtype : 'fieldcontainer', 
										layout : 'hbox',
										defaults : {
										    labelSeparator : '',
										    labelAlign : 'top'
										},
										items : [{
											xtype : 'customtextarea',
											fieldLabel : 'Notes',
											width : 500,
											name : 'notes'
											
										},{
											xtype : 'checkbox',
											fieldLabel : 'Flagged',
											width : 60,
											margin : '0 0 0 5',
											name : 'isFlagged'
										},{
											xtype : 'customnumberfield',
											fieldLabel : 'Estimated Gross',
											width : 100,
											margin : '0 0 0 5',
											name : 'estimatedGross'
										}]
									},{
										xtype : 'grid',
										scrollable : true,
										margin : '10 0 10 0',
										style : 'border : 1px solid #d0d0d0',
										height : 200,
										width : 800,
										columns : [{
											text : 'Pay Details',
											flex : 1,
											dataIndex : 'payDetails'
										},{
											text : 'Amount',
											dataIndex : 'amount'
										},{
											text : 'Account',
											dataIndex : 'account'
										}]
									},
									{
										xtype : 'fieldcontainer',
										items : [{
												        xtype : 'label'	,
												        text : '<<'
											        },
													{
														xtype : 'button',
														text : 'First',
														reference : 'firstButton',
														tooltip : 'Get first Pay Card in Batch',
														margin : '0 0 0 5',
														handler : 'onFirstBtnClick'
													},{
														xtype : 'button',
														text : 'Prev',
														tooltip : 'Get previous Pay Card in Batch',
														margin : '0 0 0 5',
														reference : 'prevButton',
														handler : 'onPrevBtnClick'
													},{
														xtype : 'button',
														text : '< Flagged',
														tooltip : "Get previous 'Flagged' Time Card in Batch",
														reference : 'backFlaggedButton',
														margin : '0 0 0 5',
														handler : 'onPrevFlaggedBtnClick'
													},
													{
														xtype : 'button',
														text : 'Flagged >',
														reference : 'forwardFlaggedButton',
														tooltip : "Get next 'Flagged' Time Card in Batch",
														margin : '0 0 0 5',
														//hidden : (sessionStorage.getItem("tc_forceNoFringeCalculation") == "1" ? false : true),
														handler : 'onNextFlaggedBtnClick'
													},
													{
														xtype : 'button',
														text : 'Next',
														reference : 'nextButton',
														tooltip : "Get next Pay Card in Batch",
														margin : '0 0 0 5',
														handler : 'onNextBtnClick'
													},
													{
														xtype : 'button',
														text : 'Last',
														tooltip : "Get last Pay Card in Batch",
														reference : 'lastButton',
														margin : '0 0 0 5',
														handler : 'onLastBtnClick'
													},
													{
														xtype : 'label',
														margin : '0 0 0 5',
														text : '>>'
													}]
									},
									{
										xtype : 'fieldcontainer',
										items : [{
											xtype : 'button',
											text : 'Compute+Save',
											reference : 'computeAndSaveButton',
											handler : 'onComputeAndSaveClick'
										},{
											xtype : 'button',
											text : 'Save Only',
											reference : 'saveOnlyButton',
											margin : '0 0 0 5',
											handler : 'onSaveOnlyBtnClick'
										},{
											xtype : 'button',
											text : 'Rules',
											reference : 'rulesButton',
											margin : '0 0 0 5',
											handler : 'onRulesBtnClick'
										},{
											xtype : 'button',
											text : 'Refresh',
											reference : 'refreshButton',
											margin : '0 0 0 5',
											handler : 'onRefreshBtnClick'
										},{
											xtype : 'button',
											text : 'Reimbursements',
											reference : 'reimbersementButton',
											margin : '0 0 0 5',
											handler : 'onReimbursementsBtnClick'
										},{
											xtype : 'button',
											text : 'Deductions',
											reference : 'deductionButton',
											margin : '0 0 0 5',
											handler : 'onDeductionsBtnClick'
										},
										{
											xtype : 'button',
											text : 'Fringes',
											margin : '0 0 0 5',
											reference : 'fringesButton',
											handler : 'onFringesBtnClick'
										},
										{
											xtype : 'button',
											text : 'Override',
											margin : '0 0 0 5',
											reference : 'overrideButton',
											handler : 'onOverrideBtnClick'
										}]
									},
									{
										xtype : 'fieldcontainer',
										items : [{
														xtype : 'button',
														text : 'Duplicate Employee to following day',
														reference : 'duplicateEmployeeToFollowingdayButton',
														handler : 'onDuplicateEmployeeToFollowingdayBtnClick'
													},{
														xtype : 'button',
														text : 'Duplicate Employee & Times to following day',
														reference : 'duplicateEmployeeAndTimesToFollowingday',
														margin : '0 0 0 5',
														handler : 'onDuplicateEmployeeAndTimesToFollowingdayBtnClick'
													},{
														xtype : 'button',
														text : 'Input next timecard',
														reference : 'inputNextTimecardButton',
														margin : '0 0 0 5',
														handler : 'onInputNextTimecardBtnClick'
													},{
														xtype : 'button',
														text : 'Retain times for next timecard',
														margin : '0 0 0 5',
														reference : 'retainTimesForNextTimecardButton',
														handler : 'onRetainTimesForNextTimecardBtnClick'
													},
													{
														xtype : 'button',
														text : 'Help',
														margin : '0 0 0 5',
														reference : 'nonVenueHelpButton',
														handler : 'onHelpBtnClick'
													}]
									}]
					         }	
					]
						
					}]
				});
