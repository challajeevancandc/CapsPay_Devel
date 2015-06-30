/**
 * Admin's setup - PaymentType detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.paymenttype.PaymentTypeDetail',
				{
					extend : 'Ext.container.Container',
					xtype : 'setup-paymenttypedetail',
					title : 'Benefit Group',
					requires : [
							'Ext.container.Container',
							'Ext.grid.filters.Filters',
							'CapsPay.view.setup.paymenttype.PaymentTypeDetailController',
							'CapsPay.view.setup.paymenttype.PaymentTypeDetailModel',
							'CapsPay.view.setup.paymenttype.PaymentTypeForm' ],
					controller : 'setuppaymenttypedetailctrl',
					viewModel : {
						type : 'setuppaymenttypedetailviewmodel'
					},
					// added property to get the grid object and form xtype
					// dynamically
					gridObjXtype : 'customgrid',
					formObjXtype : 'setuppaymenttypeform',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [
							{
								region : 'center',
								xtype : 'customgrid',
								enablePaging:{storeName : '{setupPaymentTypeList}'},
								titleText : 'Payment Type Maintenance',
								reference : 'paymentTypeGrid',
								columns : [
										{
											xtype : 'rownumberer',
											width : 40
										},
										{
											text : 'IdPay Type',
											hidden : true,
											minWidth : 200,
											//flex : 1,
											dataIndex : 'id'
										},
										{
											text : 'Pay Type',
											minWidth : 100,
											// flex : 1,
											dataIndex : 'paymentType'
										},
										{
											text : 'Description',
											minWidth : 200,
										    flex : 1,
											dataIndex : 'description'
										},
										{
											text : 'Multiplier',
											minWidth : 100,
											align:'right',
										    //flex : 1,
											dataIndex : 'multiplier'
										},
										{
											text : 'Sort Order',
											minWidth : 100,
										    //flex : 1,
											dataIndex : 'sortOrder'
										},
										{
											text : 'Status',
											minWidth : 100,
										    //flex : 1,
											dataIndex : 'status'
										},
										{
											text : 'Exp Mask',
											minWidth : 150,
										    //flex : 1,
											dataIndex : 'expenseMask'
										},
										{
											text : 'Exp Mask Corp',
											minWidth : 150,
										    //flex : 1,
											dataIndex : 'expenseMaskCorporation'
										},
										{
											text : 'Rev Mask',
											minWidth : 100,
										    //flex : 1,
											dataIndex : 'revenueMask'
										},
										{
											text : 'Rev Mask Corp',
											minWidth : 150,
										    //flex : 1,
											dataIndex : 'revenueMaskCorporation'
										},
										{
											text : 'Is Vacation',
											minWidth : 100,
											hidden:true,
										    //flex : 1,
											dataIndex : 'isVacationPay'
										},
										{
											text : 'Is Usage',
											minWidth : 100,
											hidden:true,
										    //flex : 1,
											dataIndex : 'isUsage'
										},
										{
											text : 'Is Taxable',
											minWidth : 100,
											hidden:true,
										    //flex : 1,
											dataIndex : 'isTaxable'
										},
										{
											text : 'Is Session',
											minWidth : 100,
											hidden:true,
										    //flex : 1,
											dataIndex : 'isSession'
										},
										{
											text : 'Is Multiple',
											minWidth : 100,
											hidden:true,
										    //flex : 1,
											dataIndex : 'isMultiple'
										},
										{
											text : 'Is Misc',
											minWidth : 100,
											hidden:true,
										    //flex : 1,
											dataIndex : 'isMisc'
										},
										{
											text : 'Is Holiday',
											minWidth : 100,
											hidden:true,
										    //flex : 1,
											dataIndex : 'isHolidayPay'
										},
										{
											text : 'Is Fringeable',
											minWidth : 100,
											hidden:true,
										    //flex : 1,
											dataIndex : 'isFringeablePay'
										},
										{
											text : 'Is Feesable',
											minWidth : 100,
											hidden:true,
										    //flex : 1,
											dataIndex : 'isFeesable'
										},
										{
											text : 'Is Expense',
											minWidth : 100,
											hidden:true,
										    //flex : 1,
											dataIndex : 'isExpense'
										},
										{
											text : 'Is Compable',
											minWidth : 100,
											hidden:true,
										    //flex : 1,
											dataIndex : 'isCompable'
										},
										{
											text : 'Is Commissionable',
											minWidth : 120,
											hidden:true,
										    //flex : 1,
											dataIndex : 'isCommissionable'
										},
										{
											text : 'Is Regular Pay',
											minWidth : 120,
											hidden:true,
										    //flex : 1,
											dataIndex : 'isRegularPay'
										},
										{
											text : 'Is Overtime Pay',
											minWidth : 100,
											hidden:true,
										    //flex : 1,
											dataIndex : 'isOvertimePay'
										},
										{
											text : 'Is Artist',
											minWidth : 120,
											hidden:true,
										    //flex : 1,
											dataIndex : 'isArtist'
										},
										{
											text : 'Show Hours',
											minWidth : 100,
											hidden:true,
										    //flex : 1,
											dataIndex : 'showHours'
										},
										{
											text : 'Show Location',
											minWidth : 100,
											hidden:true,
										    //flex : 1,
											dataIndex : 'showLocation'
										},
										{
											text : 'Sicktime Accrual',
											minWidth : 120,
											hidden:true,
										    //flex : 1,
											dataIndex : 'sicktimeAccrual'
										},
										 {
											text : 'Update User',
											minWidth : 130,
											hidden : true,
											// flex : 1,
											dataIndex : 'updateUser'
										}, {
											text : 'updateDateTime',
											minWidth : 130,
											hidden : true,
											// flex : 1,
											dataIndex : 'updateDateTime'
										}, {
											text : 'Update Count',
											minWidth : 130,
											hidden : true,
											// flex : 1,
											dataIndex : 'updateCount'
										} ],
								bind : {
									store : '{setupPaymentTypeList}'
								},
								flex : 1,
								listeners : {
									itemclick : 'onPaymentTypeSelect'
								}
							}, {
								xtype : 'setuppaymenttypeform',
								region : 'south',
								url : '',
								flex : 1,
								split : true,
								collapsible : true,
								hideCollapseTool : true,
								header : false,
								isCopyBtn : false,
								reference : 'paymentTypeForm'
							} ]
				});