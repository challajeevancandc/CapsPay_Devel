/**
 * one day sag timecard view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.timecard.onedaysagtimecard.OneDaySagTimecard', {
					extend : 'Ext.form.Panel',
					xtype : 'onedaysagtimecard',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.timecard.onedaysagtimecard.OneDaySagTimecardController',
							'CapsPay.view.timecard.onedaysagtimecard.OneDaySagTimecardModel'],
					controller : 'onedaysagtimecard-viewctrl',
					viewModel : {
						type : 'onedaysagtimecard-viewmodel'
					},
					scrollable : true,
					
					tbar : [{
						xtype : 'fieldcontainer',
						reference : 'employeeDetailPanel',
						layout : {
							type : 'column',
							pack : 'start'
						},
						items : [{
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
						}]
					}],
					items : [{
						xtype : 'form',
						reference : 'oneDaySagVoucherForm',
//						frame : true,
						width : 892,
						layout: {
					        type: 'vbox'
					},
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
											        	 xtype : 'hiddenfield',
											        	 reference : 'projectEmployeeField',
											        	 name : 'projectEmployeeId'
											         },
											         {
											        	 xtype : 'hiddenfield',
											        	 name : 'contractType'
											         },
											         {
											        	 xtype : 'hiddenfield',
											        	 name : 'employeeId'
											         },
											          {
											        	 xtype : 'hiddenfield',
											        	 name : 'timecardTypeId'
											         },
											         {
											        	 xtype : 'hiddenfield',
											        	 reference : 'timecardHeaderId',
											        	 name : 'timecardHeaderId'
											         },
											         {
											        	 xtype : 'hiddenfield',
											        	 reference : 'timecardDayId',
											        	 name : 'timecardDayId'
											         },
											         {
											        	 xtype : 'hiddenfield',
											        	 reference : 'unionLocalId',
											        	 name : 'unionLocalId'
											         },
											          {
											        	 xtype : 'hiddenfield',
											        	 name : 'timecardType'
											         },		
											         {
														xtype : 'hiddenfield',
														name : 'eorEmployeeId',
														reference : 'eorEmployeeIdField'
													},{
														xtype : 'displayfield',
														name : 'lastName',
														reference : 'lastNameField',
														width : 100,
														fieldLabel : 'Last Name'
													},{
														xtype : 'displayfield',
														name : 'firstName',
														reference : 'firstNameField',
														width : 100,
														fieldLabel : 'First Name'
													},{
														xtype : 'displayfield',
														name : 'projectName',
														reference : 'projectNameField',
														width : 310,
														fieldLabel : 'Production Title'
													},{
														xtype : 'displayfield',
														name : 'basicWageRate',
														reference : 'basicWageRateField',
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
													items : [ {
														xtype : 'displayfield',
														name : 'ssn',
														reference : 'ssnField',
														width : 100,
														fieldLabel : 'SSN'
													},{
														xtype : 'textfield',
														name : 'voucherNumber',
														width : 100,
														maxLength : 45,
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
														reference : 'unionLocalCombo',
														fieldLabel : 'Union Local',
														listeners : {
															select : 'onUnionLocalSelect'
														}
													}, {
														xtype : 'combo',
														fieldLabel : 'Job Title',
														width : 200,
														bind : {
															store : '{jobTitleComboList}'
														},
														listConfig : {
															minWidth : 300
														},
														valueField : 'occupationCode',
														displayField : 'description',
														/*tpl: Ext.create('Ext.XTemplate',
												                  '<tpl for=".">',
												                   '<div class="x-boundlist-item">',
												                     '{occupationCode} - {description}',
												                   '</div>',
												                  '</tpl>'
														),*/
														queryMode : 'local',
														name : 'occupationCode',
														reference : 'jobTitleCombo'
													},{
														xtype : 'numberfield',
														name : 'negotiationRate',
														width : 60,
														reference : 'dailyPayField',
														fieldLabel : 'Daily Pay',
														hideTrigger: true,
												        keyNavEnabled: false,
												        mouseWheelEnabled: false,
												        allowNegative: false,
												        allowDecimals : true,
												        decimalSeparator : '.',
														decimalPrecision : 2,
														renderer : Ext.util.Format.numberRenderer('0.00')
													},{
														xtype : 'numberfield',
														name : 'guaranteeHours',
														reference : 'guaranteeHoursField',
														margin : '0 0 0 0',
														width : 50,
														fieldLabel : '/ Hours',
														hideTrigger: true,
												        keyNavEnabled: false,
												        mouseWheelEnabled: false,
												        allowNegative: false,
												        allowDecimals : true,
												        decimalSeparator : '.',
														decimalPrecision : 2,
														renderer : Ext.util.Format.numberRenderer('0.00')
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
												xtype : 'numberfield',
												name : 'meal1Start',
												reference : 'meal1StartField',
												width : 50,
												fieldLabel : 'Start',
												hideTrigger: true,
										        keyNavEnabled: false,
										        mouseWheelEnabled: false,
										        allowNegative: false,
										        allowDecimals : true,
										        decimalSeparator : '.',
												decimalPrecision : 2,
												renderer : Ext.util.Format.numberRenderer('0.00')
											},{
												xtype : 'numberfield',
												name : 'meal1Finish',
												reference : 'meal1FinishField',
												width : 50,
												fieldLabel : 'Finish',
												hideTrigger: true,
										        keyNavEnabled: false,
										        mouseWheelEnabled: false,
										        allowNegative: false,
										        allowDecimals : true,
										        decimalSeparator : '.',
												decimalPrecision : 2,
												renderer : Ext.util.Format.numberRenderer('0.00')
											},{
												xtype : 'checkbox',
												name : 'meal1Grace',
												width : 50,
												inputValue : 1,
												uncheckedValue : 0,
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
												xtype : 'numberfield',
												name : 'meal2Start',
												reference : 'meal2StartField',
												width : 50,
												fieldLabel : 'Start',
												hideTrigger: true,
										        keyNavEnabled: false,
										        mouseWheelEnabled: false,
										        allowNegative: false,
										        allowDecimals : true,
										        decimalSeparator : '.',
												decimalPrecision : 2,
												renderer : Ext.util.Format.numberRenderer('0.00')
											},{
												xtype : 'numberfield',
												name : 'meal2Finish',
												reference : 'meal2FinishField',
												width : 50,
												fieldLabel : 'Finish',
												hideTrigger: true,
										        keyNavEnabled: false,
										        mouseWheelEnabled: false,
										        allowNegative: false,
										        allowDecimals : true,
										        decimalSeparator : '.',
												decimalPrecision : 2,
												renderer : Ext.util.Format.numberRenderer('0.00')
											},{
												xtype : 'checkbox',
												name : 'meal2Wrap',
												width : 50,
												inputValue : 1,
												uncheckedValue : 0,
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
												xtype : 'numberfield',
												name : 'travelStartBeforeWork',
												reference : 'travelStartBeforeWorkField',
												width : 50,
												fieldLabel : 'Start',
												hideTrigger: true,
										        keyNavEnabled: false,
										        mouseWheelEnabled: false,
										        allowNegative: false,
										        allowDecimals : true,
										        decimalSeparator : '.',
												decimalPrecision : 2,
												renderer : Ext.util.Format.numberRenderer('0.00')
											},{
												xtype : 'numberfield',
												name : 'travelFinishBeforeWork',
												reference : 'travelFinishBeforeWorkField',
												width : 50,
												margin : '0 0 0 5',
												fieldLabel : 'Finish',
												hideTrigger: true,
										        keyNavEnabled: false,
										        mouseWheelEnabled: false,
										        allowNegative: false,
										        allowDecimals : true,
										        decimalSeparator : '.',
												decimalPrecision : 2,
												renderer : Ext.util.Format.numberRenderer('0.00')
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
												xtype : 'numberfield',
												name : 'travelStartAfterWork',
												reference : 'travelStartAfterWorkField',
												width : 50,
												fieldLabel : 'Start',
												hideTrigger: true,
										        keyNavEnabled: false,
										        mouseWheelEnabled: false,
										        allowNegative: false,
										        allowDecimals : true,
										        decimalSeparator : '.',
												decimalPrecision : 2,
												renderer : Ext.util.Format.numberRenderer('0.00')
											},{
												xtype : 'numberfield',
												name : 'travelFinishAfterWork',
												width : 50,
												reference : 'travelFinishAfterWorkField',
												margin : '0 0 0 5',
												fieldLabel : 'Finish',
												hideTrigger: true,
										        keyNavEnabled: false,
										        mouseWheelEnabled: false,
										        allowNegative: false,
										        allowDecimals : true,
										        decimalSeparator : '.',
												decimalPrecision : 2,
												renderer : Ext.util.Format.numberRenderer('0.00')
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
											reference : 'startOfWeekField',
											name : 'startOfWeek'
											
										},{
											xtype : 'checkbox',
											fieldLabel : 'Hol',
											width : 20,
											margin : '0 0 0 5',
											inputValue : 1,
											uncheckedValue : 0,
											reference : 'holidayField',
											
											name : 'isHoliday'
										},{
											xtype : 'displayfield',
											fieldLabel : 'Work Loc',
											margin : '0 0 0 15',
											width : 150,
											reference : 'workLocationField',
											name : 'workLocation'
										},{
											xtype : 'checkbox',
											name : 'isNdb',
											width : 30,
											inputValue : 1,
											uncheckedValue : 0,
											fieldLabel : 'NDB'
										},{
											xtype : 'numberfield',
											name : 'ndbStart',
											reference : 'ndbStartField',
											width : 50,
											margin : '0 0 0 5',
											fieldLabel : 'Start',
											hideTrigger: true,
									        keyNavEnabled: false,
									        mouseWheelEnabled: false,
									        allowNegative: false,
									        allowDecimals : true,
									        decimalSeparator : '.',
											decimalPrecision : 2,
											renderer : Ext.util.Format.numberRenderer('0.00')
										},{
											xtype : 'numberfield',
											name : 'ndbEnd',
											reference : 'ndbEndField',
											width : 50,
											margin : '0 0 0 5',
											fieldLabel : 'End',
											hideTrigger: true,
									        keyNavEnabled: false,
									        mouseWheelEnabled: false,
									        allowNegative: false,
									        allowDecimals : true,
									        decimalSeparator : '.',
											decimalPrecision : 2,
											renderer : Ext.util.Format.numberRenderer('0.00')
										},{
											xtype : 'numberfield',
											name : 'workStartingTime',
											width : 80,
											margin : '0 0 0 5',
											reference : 'workStartingTimeField',
											fieldLabel : 'Starting Time',
											hideTrigger: true,
									        keyNavEnabled: false,
									        mouseWheelEnabled: false,
									        allowNegative: false,
									        allowDecimals : true,
									        decimalSeparator : '.',
											decimalPrecision : 2,
											renderer : Ext.util.Format.numberRenderer('0.00')
										},{
											xtype : 'numberfield',
											name : 'workEndTime',
											width : 100,
											margin : '0 0 0 5',
											reference : 'workEndTimeField',
											fieldLabel : 'Dismissal Time',
											hideTrigger: true,
									        keyNavEnabled: false,
									        mouseWheelEnabled: false,
									        allowNegative: false,
									        allowDecimals : true,
									        decimalSeparator : '.',
											decimalPrecision : 2,
											renderer : Ext.util.Format.numberRenderer('0.00')
										}]
									}, {
										xtype : 'fieldcontainer', 
										layout : 'hbox',
										defaults : {
										    labelSeparator : '',
										    labelAlign : 'top'
										},
										items : [{
											xtype : 'numberfield',
											fieldLabel : 'Wardrobe',
											width : 70,
											name : 'wardrobe',
											hideTrigger: true,
									        keyNavEnabled: false,
									        mouseWheelEnabled: false,
									        allowNegative: false,
									        allowDecimals : true,
									        decimalSeparator : '.',
											decimalPrecision : 2,
											renderer : Ext.util.Format.numberRenderer('0.00')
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
												xtype : 'numberfield',
												name : 'miles',
												width : 50,
												fieldLabel : 'Miles',
												hideTrigger: true,
										        keyNavEnabled: false,
										        mouseWheelEnabled: false,
										        allowNegative: false,
										        allowDecimals : true,
										        decimalSeparator : '.',
												decimalPrecision : 2,
												renderer : Ext.util.Format.numberRenderer('0.00')
											},{
												xtype : 'numberfield',
												name : 'mileage',
												margin : '0 0 0 5',
												width : 50,
												fieldLabel : '$',
												hideTrigger: true,
										        keyNavEnabled: false,
										        mouseWheelEnabled: false,
										        allowNegative: false,
										        allowDecimals : true,
										        decimalSeparator : '.',
												decimalPrecision : 2,
												renderer : Ext.util.Format.numberRenderer('0.00')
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
												name : 'isAuto',
												width : 40,
												margin : '0 0 0 5',
												inputValue : 1,
												uncheckedValue : 0,
												fieldLabel : 'Scale'
											},{
												xtype : 'numberfield',
												name : 'auto',
												margin : '0 0 0 5',
												width : 50,
												fieldLabel : '$',
												hideTrigger: true,
										        keyNavEnabled: false,
										        mouseWheelEnabled: false,
										        allowNegative: false,
										        allowDecimals : true,
										        decimalSeparator : '.',
												decimalPrecision : 2,
												renderer : Ext.util.Format.numberRenderer('0.00')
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
											    labelAlign : 'top',
											    inputValue : 1,
												uncheckedValue : 0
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
											xtype : 'numberfield',
											name : 'bump',
											width : 50,
											fieldLabel : 'Bump',
											hideTrigger: true,
									        keyNavEnabled: false,
									        mouseWheelEnabled: false,
									        allowNegative: false,
									        allowDecimals : true,
									        decimalSeparator : '.',
											decimalPrecision : 2,
											renderer : Ext.util.Format.numberRenderer('0.00')
										},{
											xtype : 'numberfield',
											name : 'allowance',
											width : 60,
											margin : '0 0 0 5',
											fieldLabel : 'Allowance',
											hideTrigger: true,
									        keyNavEnabled: false,
									        mouseWheelEnabled: false,
									        allowNegative: false,
									        allowDecimals : true,
									        decimalSeparator : '.',
											decimalPrecision : 2,
											renderer : Ext.util.Format.numberRenderer('0.00')
										}]
									},{
										xtype : 'fieldcontainer', 
										layout : 'hbox',
										defaults : {
										    labelSeparator : '',
										    labelAlign : 'top'
										},
										items : [{
											xtype : 'numberfield',
											fieldLabel : 'Props',
											width : 100,
											name : 'props',
											hideTrigger: true,
									        keyNavEnabled: false,
									        mouseWheelEnabled: false,
									        allowNegative: false,
									        allowDecimals : true,
									        decimalSeparator : '.',
											decimalPrecision : 2,
											renderer : Ext.util.Format.numberRenderer('0.00')
										},{
											xtype : 'combo',
											fieldLabel : 'Status',
											width : 150,
											margin : '0 0 0 5',
											bind : {
												store : '{workStatusComboList}'
											},
											valueField : 'workStatusDescription',
											displayField : 'workStatusDescription',
											reference : 'workStatusCombo',
											queryMode : 'local',
											name : 'workStatusDescription'
										},{
											xtype : 'checkbox',
											fieldLabel : 'Photo Double',
											width : 100,
											reference : 'photoDoubleField',
											margin : '0 0 0 5',
											inputValue : 1,
											uncheckedValue : 0,
											name : 'isPhotoDouble'
										}, {
											xtype : 'numberfield',
											fieldLabel : 'Adjustment',
											width : 100,
											margin : '0 0 0 5',
											name : 'adjustment',
											hideTrigger: true,
									        keyNavEnabled: false,
									        mouseWheelEnabled: false,
									        allowNegative: false,
									        allowDecimals : true,
									        decimalSeparator : '.',
											decimalPrecision : 2,
											renderer : Ext.util.Format.numberRenderer('0.00')
										},{
											xtype : 'numberfield',
											fieldLabel : 'Foreign Use',
											reference : 'foreignUseField',
											width : 100,
											margin : '0 0 0 5',
											name : 'foreignUse',
											hideTrigger: true,
									        keyNavEnabled: false,
									        mouseWheelEnabled: false,
									        allowNegative: false,
									        allowDecimals : true,
									        decimalSeparator : '.',
											decimalPrecision : 2,
											renderer : Ext.util.Format.numberRenderer('0.00')
										},{
											xtype : 'numberfield',
											fieldLabel : 'Additional Spot',
											reference : 'additionalSpotField',
											width : 100,
											margin : '0 0 0 5',
											name : 'additionalSpot',
											hideTrigger: true,
									        keyNavEnabled: false,
									        mouseWheelEnabled: false,
									        allowNegative: false,
									        allowDecimals : true,
									        decimalSeparator : '.',
											decimalPrecision : 2,
											renderer : Ext.util.Format.numberRenderer('0.00')
										},{
											xtype : 'numberfield',
											fieldLabel : 'Integration Fee',
											reference : 'integrationFeeField',
											width : 100,
											margin : '0 0 0 5',
											name : 'integrationFee',
											hideTrigger: true,
									        keyNavEnabled: false,
									        mouseWheelEnabled: false,
									        allowNegative: false,
									        allowDecimals : true,
									        decimalSeparator : '.',
											decimalPrecision : 2,
											renderer : Ext.util.Format.numberRenderer('0.00')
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
											inputValue : 1,
											uncheckedValue : 0,
											name : 'isFlagged'
										},{
											xtype : 'customnumberfield',
											fieldLabel : 'Estimated Gross',
											width : 100,
											margin : '0 0 0 5',
											name : 'estimatedGross'
										}]
									},									
									
									{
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
											hidden : true,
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
											text : 'Expenses',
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
