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
					width: 700,
					height: 600,
					layout: {
					        type: 'vbox'
					},
					//defaultType: 'textfield',
					tbar : [{
						xtype : 'textfield',
						fieldLabel : 'Enter SSN',
						margin : '0 0 0 10',
						reference : 'txtSSN',
						plugins: [new CapsPay.util.InputTextMask('999-99-9999')],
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
					        	 title : 'Employee Information',
					        	 layout : 'vbox',
					        	 items : [					         
									         {
													xtype : 'fieldcontainer',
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
														width : 300,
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
														xtype : 'textfield',
														name : 'dailyPay',
														width : 100,
														fieldLabel : 'Daily Pay'
													},{
														xtype : 'textfield',
														name : 'dailyPayHours',
														width : 50,
														fieldLabel : 'Hours'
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
											width : 70,
											name : 'date'
											
										},{
											xtype : 'checkbox',
											fieldLabel : 'Hol',
											width : 20,
											name : 'isHoliday'
										},{
											xtype : 'displayfield',
											fieldLabel : 'Work Loc',
											width : 100,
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
											fieldLabel : 'Start'
										},{
											xtype : 'customnumberfield',
											name : 'ndbEnd',
											width : 50,
											fieldLabel : 'End'
										},{
											xtype : 'customnumberfield',
											name : 'startingTime',
											width : 80,
											fieldLabel : 'Starting Time'
										},{
											xtype : 'customnumberfield',
											name : 'dismissalTime',
											width : 100,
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
												width : 50,
												fieldLabel : '$'
											}]
										},{
											xtype : 'fieldcontainer',
											fieldLabel : 'Auto',
											labelAlign : 'left',
											layout : 'hbox',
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
												fieldLabel : 'Scale'
											},{
												xtype : 'customnumberfield',
												name : 'scale',
												width : 50,
												fieldLabel : '$'
											}]
										},{
											xtype : 'fieldcontainer',
											//title : 'Auto',
											layout : 'hbox',
											//bodyStyle : 'background : #F6F6F6',
											defaults : {
											    labelSeparator : '',
											    labelAlign : 'top'//,
											   // margin : '0 0 0 5'
											},
											items : [{
												xtype : 'checkbox',
												name : 'isWet',
												width : 50,
												fieldLabel : 'Wet'
											},{
												xtype : 'checkbox',
												name : 'isDust',
												width : 50,
												fieldLabel : 'Dust'
											},{
												xtype : 'checkbox',
												name : 'isSmoke',
												width : 50,
												fieldLabel : 'Smoke'
											},{
												xtype : 'checkbox',
												name : 'isSnow',
												width : 50,
												fieldLabel : 'Snow'
											},{
												xtype : 'checkbox',
												name : 'isWig',
												width : 50,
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
											width : 50,
											fieldLabel : 'Allowance'
										}]
									}]
					         }
,
					
					
					]
					
/*					items: [{
				        x: 10,
				        y: 10,
				        xtype:'label',
				        text: 'Last Name'
				    },{
				        x: 10,
				        y: 30,
				        name: 'lastName',
				        anchor:'90%'  // anchor width by percentage
				    },{
				        x: 100,
				        y: 10,
				        xtype:'label',
				        text: 'First Name'
				    },{
				        x: 100,
				        y: 30,
				        name: 'firstName',
				        anchor: '90%'  // anchor width by percentage
				    },{
				        x: 150,
				        y: 10,
				        xtype:'label',
				        text: 'Production Title'
				    },{
				        x: 150,
				        y: 30,
				        name: 'productionTitle',
				        anchor: '90%'  // anchor width by percentage
				    },{
				        x: 250,
				        y: 10,
				        xtype:'label',
				        text: 'Basic Wage Rate'
				    },{
				        x: 250,
				        y: 30,
				        name: 'basicWageRate',
				        anchor: '90%'  // anchor width by percentage
				    }]*/
					
					
				});
