Ext.define('CapsPay.view.adminview.setup.feegroup.FeeGroupForm', {
	extend: 'CapsPay.view.common.CustomForm',
	requires: ['CapsPay.view.common.CustomForm'],
	xtype: 'setup-feegroupform',
	isDuplicateBtn: false,
	autoScroll: true,
	bodyPadding: '10 10 10 10',
	layout: {
		type: 'vbox',
		align: 'stretch'
	},
	fieldDefaults: {
		labelWidth: 180,
		labelSeparator: ''
	},

	items: [{
		xtype: 'form',
		border: false,
		reference: 'feeGroup',
		items: [
			{
				xtype: 'customtextfield',
				fieldLabel: 'Fee Group Id',
				reference: 'txtFeeGroupId',
				name: 'feeGroupId',
				hidden: true
			}, {
				xtype: 'customtextfield',
				fieldLabel: 'Fee Period Id (Backend)',
				reference: 'txtFeePeriodId',
				name: 'feePeriodId',
				hidden: true
			}, {
				xtype: 'customtextfield',
				fieldLabel: 'UpdateCount',
				hidden: true,
				name: 'updateCount'
			},

			{
				xtype: 'container',
				layout: {
					type: 'hbox',
					align: 'stretch'
				},
				items: [{
					xtype: 'container',
					flex: 1,
					layout: {
						type: 'vbox',
						align: 'stretch'
					},
					defaults: {
						labelWidth: 180,
						margin: '5 10 5 0'
					},
					items: [{
						xtype: 'fieldset',
						title: 'Fee Group Configuration',
						layout: {
							type: 'hbox',
							align: 'middle',
							pack: 'center'
						},
						defaults: {
							labelWidth: 140,
							margin: '0 10 0 0',
							labelAlign: 'right'
						},
						items: [{
							xtype: 'datefield',
							fieldLabel: 'Arrival Start Date',
							reference: 'arrivalStartDateField',
							name: 'arrivalStartDate',
							format: Helper.getDefaultDateFormat(),
							allowBlank: false,
							flex: 1,
						listeners: {
							change: function(field, newValue, oldValue) {
								var form = field.up('form');
								var endDateField = form.down('[reference=arrivalEndDateField]');
								if (newValue && endDateField.getValue()) {
									// Ensure both values are Date objects
									var startDate = Ext.isDate(newValue) ? newValue : null;
									var endDate = Ext.isDate(endDateField.getValue()) ? endDateField.getValue() : null;

									if (startDate && endDate) {
										if (startDate.getFullYear() !== endDate.getFullYear()) {
											Helper.showMessage('Warning', 'Start and End dates must be in the same year.', null, Ext.MessageBox.WARNING);
										}
									}
								}
							}
						}
						}, {
							xtype: 'datefield',
							fieldLabel: 'Arrival End Date',
							reference: 'arrivalEndDateField',
							name: 'arrivalEndDate',
							format: Helper.getDefaultDateFormat(),
							allowBlank: false,
							flex: 1,
						listeners: {
							change: function(field, newValue, oldValue) {
								var form = field.up('form');
								var startDateField = form.down('[reference=arrivalStartDateField]');
								if (newValue && startDateField.getValue()) {
									// Ensure both values are Date objects
									var endDate = Ext.isDate(newValue) ? newValue : null;
									var startDate = Ext.isDate(startDateField.getValue()) ? startDateField.getValue() : null;

									if (endDate && startDate) {
										if (endDate.getFullYear() !== startDate.getFullYear()) {
											Helper.showMessage('Warning', 'Start and End dates must be in the same year.', null, Ext.MessageBox.WARNING);
										}
										if (endDate < startDate) {
											Helper.showMessage('Warning', 'End Date must be on or after Start Date.', null, Ext.MessageBox.WARNING);
										}
									}
								}
							}
						}
						}, {
							xtype: 'customnumberfield',
							fieldLabel: 'Fee Cap Amount',
							reference: 'capAmountField',
							name: 'capAmount',
							allowBlank: false,
							decimalPrecision: 2,
							minValue: 0,
							value: 0.00,
							hideTrigger: true,
							fieldStyle: 'text-align: right;',
							flex: 1,
							margin: '0 0 0 0'
						}]
					}]
				}]
			},

			{
				xtype: 'fieldset',
				title: 'Associated Fee Types',
				margin: '10 0 0 0',
				layout: 'fit',
				style: {
					backgroundColor: '#f5f5f5',
					border: '2px solid #d0d0d0',
					padding: '10px'
				},
				bodyStyle: {
					backgroundColor: '#f9f9f9'
				},
				items: [{
					xtype: 'container',
					layout: {
						type: 'hbox',
						align: 'stretch'
					},
					height: 400,
					items: [{
						xtype: 'panel',
						title: 'Available Fee Types',
						flex: 1,
						margin: '0 5 0 0',
						layout: 'fit',
						dockedItems: [{
							xtype: 'toolbar',
							dock: 'top',
							items: [{
								xtype: 'textfield',
								emptyText: 'Search fee types...',
								flex: 1,
								enableKeyEvents: true,
								listeners: {
									change: 'onSearchAvailable',
									buffer: 300
								}
							}]
						}],
						items: [{
							xtype: 'grid',
							reference: 'availableFeeTypesGrid',
							store: {
								model: 'CapsPay.model.setup.FeeType',
								data: []
							},
							selModel: {
								mode: 'MULTI'
							},
							columns: [{
								text: 'Fee Type',
								dataIndex: 'feeType',
								flex: 1,
								align: 'center',
								style: 'text-align: center;'
							}, {
								text: 'Description',
								dataIndex: 'description',
								flex: 2,
								align: 'center',
								style: 'text-align: center;'
							}],
							viewConfig: {
								emptyText: 'No available fee types',
								deferEmptyText: false
							}
						}]
					}, {
						xtype: 'container',
						width: 80,
						layout: {
							type: 'vbox',
							align: 'center',
							pack: 'center'
						},
						items: [{
							xtype: 'button',
							text: 'Add >',
							width: 70,
							margin: '5 0 5 0',
							handler: 'onAddFeeTypes',
							tooltip: 'Move selected fee types to subscribed list'
						}, {
							xtype: 'button',
							text: '< Remove',
							width: 70,
							margin: '5 0 5 0',
							handler: 'onRemoveFeeTypes',
							tooltip: 'Move selected fee types to available list'
						}, {
							xtype: 'button',
							text: 'Submit',
							width: 70,
							margin: '5 0 5 0',
							handler: 'onSubmitFeeTypes',
							tooltip: 'Submit fee type associations',
							style: {
								backgroundColor: '#01579B',
								color: 'white',
								fontWeight: 'bold'
							}
						}]
					}, {
						xtype: 'panel',
						title: 'Subscribed Fee Types (Active for this Fee Group)',
						flex: 1,
						margin: '0 0 0 5',
						layout: 'fit',
						dockedItems: [{
							xtype: 'toolbar',
							dock: 'top',
							items: [{
								xtype: 'textfield',
								emptyText: 'Search fee types...',
								flex: 1,
								enableKeyEvents: true,
								listeners: {
									change: 'onSearchSubscribed',
									buffer: 300
								}
							}]
						}],
						items: [{
							xtype: 'grid',
							reference: 'subscribedFeeTypesGrid',
							store: {
								model: 'CapsPay.model.setup.FeeTypeGroup',
								data: []
							},
							selModel: {
								mode: 'MULTI'
							},
							columns: [{
								text: 'Fee Type',
								dataIndex: 'feeType',
								flex: 1,
								align: 'center',
								style: 'text-align: center;'
							}, {
								text: 'Description',
								dataIndex: 'description',
								flex: 2,
								align: 'center',
								style: 'text-align: center;'
							}],
							viewConfig: {
								emptyText: 'No fee types subscribed. Select fee types from the left and click "Add >"',
								deferEmptyText: false
							}
						}]
					}]
				}]
			}
		]
	}]
});
