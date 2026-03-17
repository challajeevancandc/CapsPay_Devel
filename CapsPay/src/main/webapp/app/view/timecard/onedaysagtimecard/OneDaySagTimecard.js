/**
 * one day sag timecard view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.timecard.onedaysagtimecard.OneDaySagTimecard', {
	extend : 'Ext.form.Panel',
	xtype : 'onedaysagtimecard',
	requires : ['Ext.container.Container', 'CapsPay.view.timecard.onedaysagtimecard.OneDaySagTimecardController', 'CapsPay.view.timecard.onedaysagtimecard.OneDaySagTimecardModel', 'Ext.grid.plugin.CellEditing'],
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
			columnWidth : .40,
			xtype : 'combo',
			selectOnFocus : true,
			valueField : 'searchType',
			displayField : 'searchBy',
			reference : 'empSearchCombo',
			value : 'SSN',
			queryMode : 'local',
			forceSelection : true,
			bind : {
				store : '{eorEmployeeSearchComboList}'
			},
			listConfig : {
				minWidth : 300
			},
			name : '',
			listeners : {
				change : 'onEmpSearchComboSelect'
			}
		}, {
			columnWidth : .25,
			// width : 100,
			xtype : 'textfield',
			margin : '0 0 0 10',
			reference : 'txtSSN',
			width : '100%',
			maxWidth : 100,
			// name : 'ssn',
			maskType : 'ssn',
			maskRe : /[+0-9]/,
			hasFocus : true,
			listeners : {
				specialkey : 'onEnterKeyPressed'
			}
		}, {
			columnWidth : .25,
			xtype : 'customtextfield',
			margin : '0 0 0 10',
			reference : 'txtEmployee',
			hidden : true,
			width : '100%',
			maxWidth : 100,
			name : '',
			listeners : {
				specialkey : 'onEnterKeyPressed'
			}
		}, {
			columnWidth : .25,
			xtype : 'customtextfield',
			margin : '0 0 0 10',
			reference : 'txtEmployee1',
			hidden : true,
			width : '100%',
			maxWidth : 100,
			name : '',
			listeners : {
				specialkey : 'onEnterKeyPressed'
			}
		}]
	}],
	items : [{
		xtype : 'form',
		reference : 'oneDaySagVoucherForm',
		// frame : true,
		width : 1200,
		layout : {
			type : 'vbox'
		},
		items : [{
			xtype : 'fieldset',
			width : '100%',
			title : 'Employee Information',
			layout : {
				type : 'vbox',
				align : 'stretch',
				pack : 'start'
			},
			items : [{
				xtype : 'form',
				border : false,
				reference : 'employeeInformationForm',
				items : [{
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
					}, {
						xtype : 'hiddenfield',
						name : 'textId',
						reference : 'textIdReference'
					}, {
						xtype : 'hiddenfield',
						name : 'contractType'
					}, {
						xtype : 'hiddenfield',
						name : 'employeeId'
					}, {
						xtype : 'hiddenfield',
						name : 'timecardTypeId'
					}, {
						xtype : 'hiddenfield',
						name : 'updateCount'
					}, {
						xtype : 'hiddenfield',
						reference : 'timecardHeaderId',
						name : 'timecardHeaderId'
					}, {
						xtype : 'hiddenfield',
						reference : 'timecardDayId',
						name : 'timecardDayId'
					}, {
						xtype : 'hiddenfield',
						reference : 'unionLocalId',
						name : 'unionLocalId'
					}, {
						xtype : 'hiddenfield',
						name : 'timecardType'
					}, {
						xtype : 'hiddenfield',
						name : 'eorEmployeeId',
						reference : 'eorEmployeeIdField'
					}, {
						xtype : 'displayfield',
						name : 'lastName',
						reference : 'lastNameField',
						width : 100,
						fieldLabel : 'Last Name'
					}, {
						xtype : 'displayfield',
						name : 'firstName',
						reference : 'firstNameField',
						width : 100,
						fieldLabel : 'First Name'
					}, {
						xtype : 'displayfield',
						name : 'projectName',
						reference : 'projectNameField',
						width : 310,
						fieldLabel : 'Production Title'
					}, {
						xtype : 'displayfield',
						name : 'basicWageRate',
						reference : 'basicWageRateField',
						width : 150,
						fieldLabel : 'Basic Wage Rate'
					}, {
						xtype : 'displayfield',
						name : 'createdId',
						reference : 'createdByField',
						width : 150,
						fieldLabel : 'Created By'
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
						reference : 'ssnField',
						width : 100,
						fieldLabel : 'SSN'
					}, {
						xtype : 'textfield',
						name : 'voucherNumber',
						width : 100,
						maxLength : 45,
						fieldLabel : 'Voucher Number'
					}, {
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
						/*
						 * tpl: Ext.create('Ext.XTemplate', '<tpl for=".">', '<div class="x-boundlist-item">', '{occupationCode} - {description}', '</div>', '</tpl>' ),
						 */
						queryMode : 'local',
						name : 'occupationCode',
						reference : 'jobTitleCombo'
					}, {
						xtype : 'customnumberfield',
						name : 'negotiationRate',
						width : 60,
						reference : 'dailyPayField',
						fieldLabel : 'Daily Pay'/*
												 * , hideTrigger: true, keyNavEnabled: false, mouseWheelEnabled: false, allowNegative: false, allowDecimals : true, decimalSeparator : '.', decimalPrecision : 2, renderer : Ext.util.Format.numberRenderer('0.00')
												 */
					}, {
						xtype : 'customnumberfield',
						name : 'guaranteeHours',
						reference : 'guaranteeHoursField',
						margin : '0 0 0 0',
						width : 50,
						fieldLabel : '/ Hours'/*
												 * , hideTrigger: true, keyNavEnabled: false, mouseWheelEnabled: false, allowNegative: false, allowDecimals : true, decimalSeparator : '.', decimalPrecision : 2, renderer : Ext.util.Format.numberRenderer('0.00')
												 */
					}, {
						xtype : 'combo',
						width : 100,
						selectOnFocus : true,
						valueField : 'type',
						displayField : 'value',
						queryMode : 'local',
						fieldLabel : 'Tax Frequency',
						reference : 'taxFrequencyCombo',
						name : 'taxFrequency',
						bind : {
							store : '{taxFrequencyComboList}'
						}
					}, {
						xtype : 'displayfield',
						name : 'userId',
						reference : 'updatedByField',
						width : 150,
						fieldLabel : 'Updated By'
					}]
				}]
			}]
		}, {
			xtype : 'fieldset',
			title : 'Day Information',
			layout : 'vbox',
			items : [{
				xtype : 'form',
				border : false,
				reference : 'dayInformationForm',
				items : [{
					xtype : 'fieldcontainer',
					layout : 'hbox',
					defaults : {
						labelSeparator : '',
						labelAlign : 'top'// ,
					// margin : '0 0 0 10'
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
							xtype : 'textfield',
							name : 'meal1Start',
							reference : 'meal1StartField',
							width : 50,
							fieldLabel : 'Start',
							hideTrigger : true,
							keyNavEnabled : false,
							mouseWheelEnabled : false,
							allowNegative : false,
							msgTarget: 'qtip',
							validateOnBlur: true,
							validateOnChange: true,

							// Dynamically check which mode we're in
							validator: function(value) {
								var ctrl = this.lookupController();
								return ctrl.validateAndFormatTime(value, this);
							},
							listeners: {
								blur: function (field) {
									var ctrl = field.lookupController();
									ctrl.validateAndFormatTime(field.getValue(), field, true);
								},
								specialkey: function (field, e) {
									// Check for Enter key
									if (e.getKey() === Ext.EventObject.ENTER) {
										var ctrl = field.lookupController();
										ctrl.validateAndFormatTime(field.getValue(), field, true);

										// Optionally, move focus to next field after pressing Enter
										var form = field.up('form');
										if (form) {
											form.getForm().getFields().each(function (f, idx) {
												if (f === field) {
													var next = form.getForm().getFields().getAt(idx + 1);
													if (next) next.focus();
													return false; // break loop
												}
											});
										}
									}
								}
							}
						}, {
							xtype : 'textfield',
							name : 'meal1Finish',
							reference : 'meal1FinishField',
							width : 50,
							fieldLabel : 'Finish',
							hideTrigger : true,
							keyNavEnabled : false,
							mouseWheelEnabled : false,
							allowNegative : false,
							msgTarget: 'qtip',
							validateOnBlur: true,
							validateOnChange: true,

							// Dynamically check which mode we're in
							validator: function(value) {
								var ctrl = this.lookupController();
								return ctrl.validateAndFormatTime(value, this);
							},
							listeners: {
								blur: function (field) {
									var ctrl = field.lookupController();
									ctrl.validateAndFormatTime(field.getValue(), field, true);
								},
								specialkey: function (field, e) {
									// Check for Enter key
									if (e.getKey() === Ext.EventObject.ENTER) {
										var ctrl = field.lookupController();
										ctrl.validateAndFormatTime(field.getValue(), field, true);

										// Optionally, move focus to next field after pressing Enter
										var form = field.up('form');
										if (form) {
											form.getForm().getFields().each(function (f, idx) {
												if (f === field) {
													var next = form.getForm().getFields().getAt(idx + 1);
													if (next) next.focus();
													return false; // break loop
												}
											});
										}
									}
								}
							}
						}, {
							xtype : 'checkbox',
							name : 'meal1Grace',
							width : 50,
							inputValue : 1,
							uncheckedValue : 0,
							fieldLabel : 'Grace'
						}]
					}, {
						xtype : 'fieldset',
						title : 'Meal 2',
						layout : 'hbox',
						defaults : {
							labelSeparator : '',
							labelAlign : 'top',
							margin : '0 0 0 5'
						},
						items : [{
							xtype : 'textfield',
							name : 'meal2Start',
							reference : 'meal2StartField',
							width : 50,
							fieldLabel : 'Start',
							hideTrigger : true,
							keyNavEnabled : false,
							mouseWheelEnabled : false,
							allowNegative : false,
							msgTarget: 'qtip',
							validateOnBlur: true,
							validateOnChange: true,

							// Dynamically check which mode we're in
							validator: function(value) {
								var ctrl = this.lookupController();
								return ctrl.validateAndFormatTime(value, this);
							},
							listeners: {
								blur: function (field) {
									var ctrl = field.lookupController();
									ctrl.validateAndFormatTime(field.getValue(), field, true);
								},
								specialkey: function (field, e) {
									// Check for Enter key
									if (e.getKey() === Ext.EventObject.ENTER) {
										var ctrl = field.lookupController();
										ctrl.validateAndFormatTime(field.getValue(), field, true);

										// Optionally, move focus to next field after pressing Enter
										var form = field.up('form');
										if (form) {
											form.getForm().getFields().each(function (f, idx) {
												if (f === field) {
													var next = form.getForm().getFields().getAt(idx + 1);
													if (next) next.focus();
													return false; // break loop
												}
											});
										}
									}
								}
							}
						}, {
							xtype : 'textfield',
							name : 'meal2Finish',
							reference : 'meal2FinishField',
							width : 50,
							fieldLabel : 'Finish',
							hideTrigger : true,
							keyNavEnabled : false,
							mouseWheelEnabled : false,
							allowNegative : false,
							msgTarget: 'qtip',
							validateOnBlur: true,
							validateOnChange: true,

							// Dynamically check which mode we're in
							validator: function(value) {
								var ctrl = this.lookupController();
								return ctrl.validateAndFormatTime(value, this);
							},
							listeners: {
								blur: function (field) {
									var ctrl = field.lookupController();
									ctrl.validateAndFormatTime(field.getValue(), field, true);
								},
								specialkey: function (field, e) {
									// Check for Enter key
									if (e.getKey() === Ext.EventObject.ENTER) {
										var ctrl = field.lookupController();
										ctrl.validateAndFormatTime(field.getValue(), field, true);

										// Optionally, move focus to next field after pressing Enter
										var form = field.up('form');
										if (form) {
											form.getForm().getFields().each(function (f, idx) {
												if (f === field) {
													var next = form.getForm().getFields().getAt(idx + 1);
													if (next) next.focus();
													return false; // break loop
												}
											});
										}
									}
								}
							}
						}, {
							xtype : 'checkbox',
							name : 'meal2Wrap',
							width : 50,
							inputValue : 1,
							uncheckedValue : 0,
							fieldLabel : 'Wrap'
						}]
					}, {
						xtype : 'fieldset',
						title : 'Travel before work',
						layout : 'hbox',
						defaults : {
							labelSeparator : '',
							labelAlign : 'top'
						},
						items : [{
							xtype : 'textfield',
							name : 'travelStartBeforeWork',
							reference : 'travelStartBeforeWorkField',
							width : 50,
							fieldLabel : 'Start',
							hideTrigger : true,
							keyNavEnabled : false,
							mouseWheelEnabled : false,
							allowNegative : false,
							msgTarget: 'qtip',
							validateOnBlur: true,
							validateOnChange: true,

							// Dynamically check which mode we're in
							validator: function(value) {
								var ctrl = this.lookupController();
								return ctrl.validateAndFormatTime(value, this);
							},
							listeners: {
								blur: function (field) {
									var ctrl = field.lookupController();
									ctrl.validateAndFormatTime(field.getValue(), field, true);
								},
								specialkey: function (field, e) {
									// Check for Enter key
									if (e.getKey() === Ext.EventObject.ENTER) {
										var ctrl = field.lookupController();
										ctrl.validateAndFormatTime(field.getValue(), field, true);

										// Optionally, move focus to next field after pressing Enter
										var form = field.up('form');
										if (form) {
											form.getForm().getFields().each(function (f, idx) {
												if (f === field) {
													var next = form.getForm().getFields().getAt(idx + 1);
													if (next) next.focus();
													return false; // break loop
												}
											});
										}
									}
								}
							}
						}, {
							xtype : 'textfield',
							name : 'travelFinishBeforeWork',
							reference : 'travelFinishBeforeWorkField',
							width : 50,
							margin : '0 0 0 5',
							fieldLabel : 'Finish',
							hideTrigger : true,
							keyNavEnabled : false,
							mouseWheelEnabled : false,
							allowNegative : false,
							msgTarget: 'qtip',
							validateOnBlur: true,
							validateOnChange: true,

							// Dynamically check which mode we're in
							validator: function(value) {
								var ctrl = this.lookupController();
								return ctrl.validateAndFormatTime(value, this);
							},
							listeners: {
								blur: function (field) {
									var ctrl = field.lookupController();
									ctrl.validateAndFormatTime(field.getValue(), field, true);
								},
								specialkey: function (field, e) {
									// Check for Enter key
									if (e.getKey() === Ext.EventObject.ENTER) {
										var ctrl = field.lookupController();
										ctrl.validateAndFormatTime(field.getValue(), field, true);

										// Optionally, move focus to next field after pressing Enter
										var form = field.up('form');
										if (form) {
											form.getForm().getFields().each(function (f, idx) {
												if (f === field) {
													var next = form.getForm().getFields().getAt(idx + 1);
													if (next) next.focus();
													return false; // break loop
												}
											});
										}
									}
								}
							}
						}]
					}, {
						xtype : 'fieldset',
						title : 'Travel after work',
						layout : 'hbox',
						// bodyStyle : 'background : #F6F6F6',
						defaults : {
							labelSeparator : '',
							labelAlign : 'top'// ,
						// margin : '0 0 0 5'
						},
						items : [{
							xtype : 'textfield',
							name : 'travelStartAfterWork',
							reference : 'travelStartAfterWorkField',
							width : 50,
							fieldLabel : 'Start',
							hideTrigger : true,
							keyNavEnabled : false,
							mouseWheelEnabled : false,
							allowNegative : false,
							msgTarget: 'qtip',
							validateOnBlur: true,
							validateOnChange: true,

							// Dynamically check which mode we're in
							validator: function(value) {
								var ctrl = this.lookupController();
								return ctrl.validateAndFormatTime(value, this);
							},
							listeners: {
								blur: function (field) {
									var ctrl = field.lookupController();
									ctrl.validateAndFormatTime(field.getValue(), field, true);
								},
								specialkey: function (field, e) {
									// Check for Enter key
									if (e.getKey() === Ext.EventObject.ENTER) {
										var ctrl = field.lookupController();
										ctrl.validateAndFormatTime(field.getValue(), field, true);

										// Optionally, move focus to next field after pressing Enter
										var form = field.up('form');
										if (form) {
											form.getForm().getFields().each(function (f, idx) {
												if (f === field) {
													var next = form.getForm().getFields().getAt(idx + 1);
													if (next) next.focus();
													return false; // break loop
												}
											});
										}
									}
								}
							}
						}, {
							xtype : 'textfield',
							name : 'travelFinishAfterWork',
							width : 50,
							reference : 'travelFinishAfterWorkField',
							margin : '0 0 0 5',
							fieldLabel : 'Finish',
							hideTrigger : true,
							keyNavEnabled : false,
							mouseWheelEnabled : false,
							allowNegative : false,
							msgTarget: 'qtip',
							validateOnBlur: true,
							validateOnChange: true,

							// Dynamically check which mode we're in
							validator: function(value) {
								var ctrl = this.lookupController();
								return ctrl.validateAndFormatTime(value, this);
							},
							listeners: {
								blur: function (field) {
									var ctrl = field.lookupController();
									ctrl.validateAndFormatTime(field.getValue(), field, true);
								},
								specialkey: function (field, e) {
									// Check for Enter key
									if (e.getKey() === Ext.EventObject.ENTER) {
										var ctrl = field.lookupController();
										ctrl.validateAndFormatTime(field.getValue(), field, true);

										// Optionally, move focus to next field after pressing Enter
										var form = field.up('form');
										if (form) {
											form.getForm().getFields().each(function (f, idx) {
												if (f === field) {
													var next = form.getForm().getFields().getAt(idx + 1);
													if (next) next.focus();
													return false; // break loop
												}
											});
										}
									}
								}
							}
						}]
					}]
				}, {
					xtype : 'fieldcontainer',
					layout : 'hbox',
					align: 'middle',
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

					}, {
						xtype : 'checkbox',
						fieldLabel : 'Hol',
						width : 20,
						margin : '0 0 0 5',
						inputValue : 1,
						uncheckedValue : 0,
						reference : 'holidayField',
						name : 'isHoliday'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Work Loc',
						margin : '0 0 0 15',
						width : 150,
						reference : 'workLocationField',
						name : 'workLocation'
					}, {
						xtype : 'checkbox',
						name : 'isNdb',
						width : 30,
						inputValue : 1,
						uncheckedValue : 0,
						fieldLabel : 'NDB'
					}, {
						xtype : 'textfield',
						name : 'ndbStart',
						reference : 'ndbStartField',
						width : 50,
						margin : '0 0 0 5',
						fieldLabel : 'Start',
						hideTrigger : true,
						keyNavEnabled : false,
						mouseWheelEnabled : false,
						allowNegative : false,
						msgTarget: 'qtip',
						validateOnBlur: true,
						validateOnChange: true,

						// Dynamically check which mode we're in
						validator: function(value) {
							var ctrl = this.lookupController();
							return ctrl.validateAndFormatTime(value, this);
						},
						listeners: {
							blur: function (field) {
								var ctrl = field.lookupController();
								ctrl.validateAndFormatTime(field.getValue(), field, true);
							},
							specialkey: function (field, e) {
								// Check for Enter key
								if (e.getKey() === Ext.EventObject.ENTER) {
									var ctrl = field.lookupController();
									ctrl.validateAndFormatTime(field.getValue(), field, true);

									// Optionally, move focus to next field after pressing Enter
									var form = field.up('form');
									if (form) {
										form.getForm().getFields().each(function (f, idx) {
											if (f === field) {
												var next = form.getForm().getFields().getAt(idx + 1);
												if (next) next.focus();
												return false; // break loop
											}
										});
									}
								}
							}
						}
					}, {
						xtype : 'textfield',
						name : 'ndbEnd',
						reference : 'ndbEndField',
						width : 50,
						margin : '0 0 0 5',
						fieldLabel : 'End',
						hideTrigger : true,
						keyNavEnabled : false,
						mouseWheelEnabled : false,
						allowNegative : false,
						msgTarget: 'qtip',
						validateOnBlur: true,
						validateOnChange: true,

						// Dynamically check which mode we're in
						validator: function(value) {
							var ctrl = this.lookupController();
							return ctrl.validateAndFormatTime(value, this);
						},
						listeners: {
							blur: function(field) {
								var ctrl = field.lookupController();
								ctrl.validateAndFormatTime(field.getValue(), field, true);
							}
						}
					},{
						xtype : 'textfield',
						name : 'workStartingTime',
						width : 80,
						height: 26, // fixes height, prevents layout resize
						style: 'margin-top: 0px;',
						margin : '0 0 0 5',
						maxValue : 24,
						minValue : 0,
						reference : 'workStartingTimeField',
						fieldLabel : 'Starting Time',
						msgTarget: 'qtip',
						validateOnBlur: true,
						validateOnChange: true,

						// Dynamically check which mode we're in
						validator: function(value) {
							var ctrl = this.lookupController();
							return ctrl.validateAndFormatTime(value, this);
						},
						listeners: {
							blur: function (field) {
								var ctrl = field.lookupController();
								ctrl.validateAndFormatTime(field.getValue(), field, true);
							},
							specialkey: function (field, e) {
								// Check for Enter key
								if (e.getKey() === Ext.EventObject.ENTER) {
									var ctrl = field.lookupController();
									ctrl.validateAndFormatTime(field.getValue(), field, true);

									// Optionally, move focus to next field after pressing Enter
									var form = field.up('form');
									if (form) {
										form.getForm().getFields().each(function (f, idx) {
											if (f === field) {
												var next = form.getForm().getFields().getAt(idx + 1);
												if (next) next.focus();
												return false; // break loop
											}
										});
									}
								}
							}
						}
					}, {
						xtype: 'textfield',
						name: 'workEndTime',
						width: 100,
						margin: '0 0 0 5',
						maxValue: 48,
						minValue: 0,
						reference: 'workEndTimeField',
						fieldLabel: 'Dismissal Time',
						msgTarget: 'qtip',
						validateOnBlur: true,
						validateOnChange: true,

						// Dynamically check which mode we're in
						validator: function(value) {
							var ctrl = this.lookupController();
							return ctrl.validateAndFormatTime(value, this);
						},
						listeners: {
							blur: function (field) {
								var ctrl = field.lookupController();
								ctrl.validateAndFormatTime(field.getValue(), field, true);
							},
							specialkey: function (field, e) {
								// Check for Enter key
								if (e.getKey() === Ext.EventObject.ENTER) {
									var ctrl = field.lookupController();
									ctrl.validateAndFormatTime(field.getValue(), field, true);

									// Optionally, move focus to next field after pressing Enter
									var form = field.up('form');
									if (form) {
										form.getForm().getFields().each(function (f, idx) {
											if (f === field) {
												var next = form.getForm().getFields().getAt(idx + 1);
												if (next) next.focus();
												return false; // break loop
											}
										});
									}
								}
							}
						}
					}, {
						xtype: 'segmentedbutton',
						reference: 'oneDayTimeFormatToggle',
						name: 'isStandardTime',
						allowDepress: false,
						margin : '18 0 15 0',
						style: 'margin-top:5px;',
						defaults: {
							cls: 'seg-btn-toggle seg-btn-inactive'
						},
						items: [
							{
								text: 'Military Decimals',
								value: 0,
								pressed: true,
								cls: 'seg-btn-toggle seg-btn-active'
							},
							{
								text: 'Military Minutes',
								value: 1,
								cls: 'seg-btn-toggle seg-btn-inactive'
							}
						],
						listeners: {
							toggle: function(segBtn) {
								segBtn.items.each(function(item) {
									if (item.pressed) {
										item.addCls('seg-btn-active');
										item.removeCls('seg-btn-inactive');
										var ctrl = segBtn.lookupController();
										ctrl.onTimeFormatChanged();
									} else {
										item.addCls('seg-btn-inactive');
										item.removeCls('seg-btn-active');
									}
								});
							}
						}
					}, {
						xtype: 'button',
						ui: 'plain',
						cls: 'time-chart-info-btn',
						width: 18,
						height: 18,
						margin : '23 0 15 0',
						// tooltip shows on hover
						tooltip: 'Time Conversion Chart',
						// small 'i' glyph; replace with iconCls if you have an icon font
						html: '<span class="time-chart-info-i">i</span>',
						handler: function(btn) {
							// prefer lookupController if available
							var ctrl = btn.lookupController ? btn.lookupController() : (Ext.ComponentQuery.query('#Timecard')[0] && Ext.ComponentQuery.query('#Timecard')[0].getController && Ext.ComponentQuery.query('#Timecard')[0].getController());
							if (ctrl && ctrl.showTimeConversionPopup) {
								ctrl.showTimeConversionPopup(null, { showChartImmediately: true });
							}
						}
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
						hideTrigger : true,
						keyNavEnabled : false,
						mouseWheelEnabled : false,
						allowNegative : false,
						allowDecimals : true,
						decimalSeparator : '.',
						decimalPrecision : 2
					}, {
						xtype : 'fieldcontainer',
						fieldLabel : 'Mileage',
						labelAlign : 'left',
						layout : 'hbox',
						width : 190,
						margin : '0 0 0 5',
						labelWidth : 50,
						labelStyle : 'vertical-align: bottom;',
						// bodyStyle : 'background : #F6F6F6',
						defaults : {
							labelSeparator : '',
							labelAlign : 'top'// ,
						// margin : '0 0 0 5'
						},
						items : [{
							xtype : 'numberfield',
							name : 'miles',
							width : 80,
							fieldLabel : 'Taxable Miles',
							hideTrigger : true,
							keyNavEnabled : false,
							mouseWheelEnabled : false,
							allowNegative : false,
							allowDecimals : true,
							decimalSeparator : '.',
							decimalPrecision : 2
						}, {
							xtype : 'numberfield',
							name : 'mileage',
							margin : '0 0 0 5',
							width : 50,
							fieldLabel : '$',
							readOnly : true,
							hideTrigger : true,
							keyNavEnabled : false,
							mouseWheelEnabled : false,
							allowNegative : false,
							allowDecimals : true,
							decimalSeparator : '.',
							decimalPrecision : 2
						}]
					}, {
						xtype : 'fieldcontainer',
						fieldLabel : 'Auto',
						labelAlign : 'left',
						layout : 'hbox',
						width : 160,
						margin : '0 0 0 5',
						labelWidth : 30,
						labelStyle : 'vertical-align: bottom;',
						// bodyStyle : 'background : #F6F6F6',
						defaults : {
							labelSeparator : '',
							labelAlign : 'top'// ,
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
						}, {
							xtype : 'numberfield',
							name : 'auto',
							reference : 'autoScaleField',
							margin : '0 0 0 5',
							width : 50,
							fieldLabel : '$',
							hideTrigger : true,
							keyNavEnabled : false,
							mouseWheelEnabled : false,
							allowNegative : false,
							allowDecimals : true,
							decimalSeparator : '.',
							decimalPrecision : 2
						}]
					}, {
						xtype : 'fieldcontainer',
						// title : 'Auto',
						layout : 'hbox',
						width : 280,
						margin : '0 0 0 5',
						// bodyStyle : 'background : #F6F6F6',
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
						}, {
							xtype : 'checkbox',
							name : 'isDust',
							width : 40,
							fieldLabel : 'Dust'
						}, {
							xtype : 'checkbox',
							name : 'isSmoke',
							width : 50,
							fieldLabel : 'Smoke'
						}, {
							xtype : 'checkbox',
							name : 'isSnow',
							width : 40,
							fieldLabel : 'Snow'
						}, {
							xtype : 'checkbox',
							name : 'isWig',
							width : 40,
							fieldLabel : 'Wig'
						}, {
							xtype : 'checkbox',
							name : 'isMakeUp',
							width : 50,
							fieldLabel : 'Make-up'
						}]
					}, {
						xtype : 'customnumberfield',
						name : 'bump',
						width : 50,
						fieldLabel : 'Bump'
					}, {
						xtype : 'customnumberfield',
						name : 'allowance',
						width : 60,
						margin : '0 0 0 5',
						fieldLabel : 'Allowance'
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
						fieldLabel : 'Props',
						width : 100,
						name : 'props'
					}, {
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
					}, {
						xtype : 'checkbox',
						fieldLabel : 'Photo Double',
						width : 100,
						reference : 'photoDoubleField',
						margin : '0 0 0 5',
						inputValue : 1,
						uncheckedValue : 0,
						name : 'isPhotoDouble'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Adjustment',
						width : 100,
						margin : '0 0 0 5',
						name : 'adjustment'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Foreign Use',
						reference : 'foreignUseField',
						width : 100,
						margin : '0 0 0 5',
						name : 'foreignUse'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Additional Spot',
						reference : 'additionalSpotField',
						width : 100,
						margin : '0 0 0 5',
						name : 'additionalSpot'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Integration Fee',
						reference : 'integrationFeeField',
						width : 100,
						margin : '0 0 0 5',
						name : 'integrationFee'
					}]
				}, {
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
						name : 'notes',
						reference : 'txtNotes'
					}, {
						xtype : 'fieldcontainer',
						layout : 'vbox',
						defaults : {
							width : 60,
						},
						items : [{
							xtype : 'checkbox',
							labelSeparator : '',
							labelAlign : 'top',
							fieldLabel : 'Flagged',
							width : 60,
							margin : '0 0 0 5',
							inputValue : 1,
							uncheckedValue : 0,
							reference : 'cbIsFlagged',
							name : 'isFlagged'
						},{
							fieldLabel : 'Source',
							reference : 'source',
							hidden : true,
							name : 'source'
						}]
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Estimated Gross',
						width : 100,
						margin : '0 0 0 5',
						reference : 'txtEstimatedGross',
						name : 'estimatedGross'
					}]
				},{
					xtype : 'fieldcontainer',
					layout : 'hbox',
					items:[{
						xtype : 'grid',
						reference : 'totalsGrid',
						scrollable : true,
						margin : '10 0 10 0',
						style : 'border : 1px solid #d0d0d0',
						height : 200,
						width : 1100,
						selModel : 'cellmodel',
						plugins : [{
							ptype : 'cellediting',
							clicksToEdit : 1,
							listeners : {
								beforeedit : function(editor, context) {
									return context.record.get('sourceType') !== 'TOTAL';
								},
								edit : function(editor, context) {
									// Prevent null-to-empty-string from marking record dirty
									var oldVal = context.originalValue;
									var newVal = context.value;
									if ((oldVal == null || oldVal === '') && (newVal == null || newVal === '')) {
										context.record.reject();
									}
								}
							}
						}],
						columns : [{
							text : 'Pay Details',
							flex : 1,
							minWidth : 450,
							dataIndex : 'keyField'
						}, {
							text : 'Amount',
							dataIndex : 'valueField'
						}, {
							text : 'Key 1',
							dataIndex : 'tk1Val',
							reference : 'totalsTk1Column',
							hidden : true,
							hideable : false,
							editor : {
								xtype : 'customtextfield',
								maxLength : 20,
								selectOnFocus : true,
								uppercaseValue : true
							}
						}, {
							text : 'Key 2',
							dataIndex : 'tk2Val',
							reference : 'totalsTk2Column',
							hidden : true,
							hideable : false,
							editor : {
								xtype : 'customtextfield',
								maxLength : 20,
								selectOnFocus : true,
								uppercaseValue : true
							}
						}, {
							text : 'Key 3',
							dataIndex : 'tk3Val',
							reference : 'totalsTk3Column',
							hidden : true,
							hideable : false,
							editor : {
								xtype : 'customtextfield',
								maxLength : 20,
								selectOnFocus : true,
								uppercaseValue : true
							}
						}, {
							text : 'Key 4',
							dataIndex : 'tk4Val',
							reference : 'totalsTk4Column',
							hidden : true,
							hideable : false,
							editor : {
								xtype : 'customtextfield',
								maxLength : 20,
								selectOnFocus : true,
								uppercaseValue : true
							}
						}, {
							text : 'Key 5',
							dataIndex : 'tk5Val',
							reference : 'totalsTk5Column',
							hidden : true,
							hideable : false,
							editor : {
								xtype : 'customtextfield',
								maxLength : 20,
								selectOnFocus : true,
								uppercaseValue : true
							}
						}, {
							text : 'Key 6',
							dataIndex : 'tk6Val',
							reference : 'totalsTk6Column',
							hidden : true,
							hideable : false,
							editor : {
								xtype : 'customtextfield',
								maxLength : 20,
								selectOnFocus : true,
								uppercaseValue : true
							}
						}, {
							text : 'Key 7',
							dataIndex : 'tk7Val',
							reference : 'totalsTk7Column',
							hidden : true,
							hideable : false,
							editor : {
								xtype : 'customtextfield',
								maxLength : 20,
								selectOnFocus : true,
								uppercaseValue : true
							}
						}, {
							text : 'Key 8',
							dataIndex : 'tk8Val',
							reference : 'totalsTk8Column',
							hidden : true,
							hideable : false,
							editor : {
								xtype : 'customtextfield',
								maxLength : 20,
								selectOnFocus : true,
								uppercaseValue : true
							}
						}, {
							text : 'Key 9',
							dataIndex : 'tk9Val',
							reference : 'totalsTk9Column',
							hidden : true,
							hideable : false,
							editor : {
								xtype : 'customtextfield',
								maxLength : 20,
								selectOnFocus : true,
								uppercaseValue : true
							}
						}, {
							text : 'Key 10',
							dataIndex : 'tk10Val',
							reference : 'totalsTk10Column',
							hidden : true,
							hideable : false,
							editor : {
								xtype : 'customtextfield',
								maxLength : 20,
								selectOnFocus : true,
								uppercaseValue : true
							}
						}],
						store : {
							fields : ['keyField', 'valueField', 'sortOrder',
								'sourceIds', 'sourceType',
								'tk1Val', 'tk2Val', 'tk3Val', 'tk4Val', 'tk5Val',
								'tk6Val', 'tk7Val', 'tk8Val', 'tk9Val', 'tk10Val'],
							data : []
						}
					}, {
						xtype: 'container',
						layout: 'column',
						cls:'btnContainer',
						/*style:{
							top:'88px !important'
						},*/
						items: [{
							xtype: 'container',
							layout: 'vbox',
							items: [{
								xtype : 'button',
				                iconCls: 'oneDAddsmall',
				                hidden : true,
				                handler: 'onAddClicked',
				                reference : 'grossAddButton',
				                style:{
									borderColor:'#FCFCFB',
									backgroundColor:'#FCFCFB',
									padding:'0px'					
								}
							}, {
								xtype: 'displayfield',
								fieldLabel: '',
								decimalPrecision: 2,
								hidden : true,
								forcePrecision : true,
								value : 0.0,
								reference: 'grossRoundValue',
								name:'roundedGross'
							},{
								xtype : 'button',
				                iconCls: 'oneDSubsmall',
				                hidden : true,
				                handler: 'onSubClicked',
				                reference : 'grossSubButton',
				                style:{
									borderColor:'#FCFCFB',
									backgroundColor:'#FCFCFB',
									padding:'0px',
									marginTop: '-10px'				
								}
							}]
						}]
					}]
				}, {
					xtype : 'fieldcontainer',
					items : [{
						xtype : 'label',
						text : '<<'
					}, {
						xtype : 'button',
						text : 'First',
						reference : 'firstButton',
						tooltip : 'Get first Pay Card in Batch',
						margin : '0 0 0 5',
						handler : 'onFirstBtnClick'
					}, {
						xtype : 'button',
						text : 'Prev',
						tooltip : 'Get previous Pay Card in Batch',
						margin : '0 0 0 5',
						reference : 'prevButton',
						handler : 'onPrevBtnClick'
					}, {
						xtype : 'button',
						text : '< Flagged',
						tooltip : "Get previous 'Flagged' Time Card in Batch",
						reference : 'backFlaggedButton',
						margin : '0 0 0 5',
						handler : 'onPrevFlaggedBtnClick'
					}, {
						xtype : 'button',
						text : 'Flagged >',
						reference : 'forwardFlaggedButton',
						tooltip : "Get next 'Flagged' Time Card in Batch",
						margin : '0 0 0 5',
						// hidden : (sessionStorage.getItem("tc_forceNoFringeCalculation") == "1" ? false : true),
						handler : 'onNextFlaggedBtnClick'
					}, {
						xtype : 'button',
						text : 'Next',
						reference : 'nextButton',
						tooltip : "Get next Pay Card in Batch",
						margin : '0 0 0 5',
						handler : 'onNextBtnClick'
					}, {
						xtype : 'button',
						text : 'Last',
						tooltip : "Get last Pay Card in Batch",
						reference : 'lastButton',
						margin : '0 0 0 5',
						handler : 'onLastBtnClick'
					}, {
						xtype : 'label',
						margin : '0 0 0 5',
						text : '>>'
					}]
				}, {
					xtype : 'fieldcontainer',
					items : [{
						xtype : 'button',
						text : 'Compute+Save',
						reference : 'computeAndSaveButton',
						handler : 'onComputeAndSaveClick'
					}, {
						xtype : 'button',
						text : 'Save COA',
						reference : 'updateCoAButton',
						margin : '0 0 0 5',
						handler : 'onUpdateCoAClick'
					}, {
						xtype : 'button',
						text : 'Save Only',
						reference : 'saveOnlyButton',
						margin : '0 0 0 5',
						hidden : true,
						handler : 'onSaveOnlyBtnClick'
					}, {
						xtype : 'button',
						text : 'Rules',
						reference : 'rulesButton',
						margin : '0 0 0 5',
						handler : 'onRulesBtnClick'
					}, {
						xtype : 'button',
						text : 'Refresh',
						reference : 'refreshButton',
						margin : '0 0 0 5',
						handler : 'onRefreshBtnClick'
					}, {
						xtype : 'button',
						text : 'Expenses',
						reference : 'reimbersementButton',
						margin : '0 0 0 5',
						handler : 'onReimbursementsBtnClick'
					}, {
						xtype : 'button',
						text : 'Deductions',
						reference : 'deductionButton',
						margin : '0 0 0 5',
						handler : 'onDeductionsBtnClick'
					}, {
						xtype : 'button',
						text : 'Fringes',
						margin : '0 0 0 5',
						reference : 'fringesButton',
						handler : 'onFringesBtnClick'
					}, {
						xtype : 'button',
						text : 'Override',
						margin : '0 0 0 5',
						reference : 'overrideButton',
						handler : 'onOverrideBtnClick'
					}, {
						xtype : 'button',
						text : 'ViewW4Info',
						margin : '0 0 0 5',
						hidden : true,
						reference : 'w4InfoButton',
						handler : 'onW4InfoBtnClick'
					}, {
						xtype : 'button',
						text : 'EOR-Emp',
						reference : 'eorEmpButton',
						handler : 'onEOREmpBtnClick',
						hidden : true,
						margin : '0 0 0 5'
					}]
				}, {
					xtype : 'fieldcontainer',
					items : [{
						xtype : 'button',
						text : 'Duplicate Employee to following day',
						reference : 'duplicateEmployeeToFollowingdayButton',
						handler : 'onDuplicateEmployeeToFollowingdayBtnClick'
					}, {
						xtype : 'button',
						text : 'Duplicate Employee & Times to following day',
						reference : 'duplicateEmployeeAndTimesToFollowingday',
						margin : '0 0 0 5',
						handler : 'onDuplicateEmployeeAndTimesToFollowingdayBtnClick'
					}, {
						xtype : 'button',
						text : 'Input next timecard',
						reference : 'inputNextTimecardButton',
						margin : '0 0 0 5',
						handler : 'onInputNextTimecardBtnClick'
					}, {
						xtype : 'button',
						text : 'Retain times for next timecard',
						margin : '0 0 0 5',
						reference : 'retainTimesForNextTimecardButton',
						handler : 'onRetainTimesForNextTimecardBtnClick'
					}, {
						xtype : 'button',
						text : 'Help',
						margin : '0 0 0 5',
						reference : 'nonVenueHelpButton',
						handler : 'onHelpBtnClick'
					}]
				}]
			}]
		}]

	}]
});
