/**
 * Eor - Eor maintenance detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.eormaintenance.EorMaintenanceDetail',
				{
					extend : 'Ext.container.Container',
					xtype : 'eor-maintenancedetail',
					title : 'EOR Maintenance',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.adminview.eor.eormaintenance.EorMaintenanceDetailModel',
							'CapsPay.view.adminview.eor.eormaintenance.EorMaintenanceDetailController',
							'CapsPay.view.adminview.eor.eormaintenance.EorMaintenanceForm' ],
					controller : 'eor-maintenancedetail-viewctrl',
					viewModel : {
						type : 'eor-maintenancedetail-viewmodel'
					},
					// added property to get the grid object and form xtype
					// dynamically
					gridReference : 'eorMaintenanceGrid',
					formReference : 'eorMaintenanceForm',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [
							{
								xtype : 'customgrid',
								// this model name property is used to add
								// column level filter based upon model data
								// type
								modelName : 'CapsPay.model.eor.Eor',
								reference : 'eorMaintenanceGrid',
								columns : [ {
									xtype : 'rownumberer'
								}, {
									text : 'Corp Code',
									minWidth : 100,
									dataIndex : 'corpCode'
								}, {
									text : 'Corp Name',
									minWidth : 300,
									flex : 1,
									dataIndex : 'corpName'
								}, {
									text : 'DBA Name',
									minWidth : 100,
									hidden : true,
									dataIndex : 'dbaName'
								}, {
									text : 'Fed Id',
									minWidth : 100,
									dataIndex : 'fedId'
								}, {
									text : 'Address 1',
									minWidth : 100,
									flex : 1,
									hidden : true,
									dataIndex : 'address1'
								}, {
									text : 'Address 2',
									minWidth : 100,
									flex : 1,
									hidden : true,
									dataIndex : 'address2'
								}, {
									text : 'City',
									minWidth : 100,
									hidden : true,
									dataIndex : 'city'
								}, {
									text : 'State',
									minWidth : 100,
									hidden : true,
									dataIndex : 'state'
								}, {
									text : 'Zip',
									minWidth : 100,
									hidden : true,
									dataIndex : 'zip'
								}, {
									text : 'Country',
									minWidth : 100,
									hidden : true,
									dataIndex : 'country'
								}, {
									text : 'Max Pmt Amt',
									minWidth : 150,
									dataIndex : 'maxPmtAmt'
								}, {
									text : 'Logo Path',
									minWidth : 150,
									hidden : true,
									dataIndex : 'logoPath'
								}, {
									text : 'Export Dir',
									minWidth : 150,
									hidden : true,
									dataIndex : 'exportDir'
								}, {
									text : 'Employer No',
									minWidth : 100,
									hidden : true,
									dataIndex : 'employerNo'
								}, {
									text : 'Accountmate Db',
									minWidth : 150,
									dataIndex : 'accountmateDb'
								}, {
									text : 'Last Invoice Num',
									minWidth : 150,
									dataIndex : 'lastInvoiceNum'
								}, {
									text : 'IsActive',
									minWidth : 100,
									dataIndex : 'isActive'
								}, {
									text : 'MasterTax Code',
									minWidth : 150,
									hidden : true,
									dataIndex : 'masterTaxCode'
								}, {
									text : 'Force SUI Res',
									minWidth : 150,
									hidden : true,
									dataIndex : 'forceSUIRes'
								}, {
									text : 'Update User',
									minWidth : 100,
									hidden : true,
									dataIndex : 'updateUser'
								}, {
									text : 'Update DateTime',
									minWidth : 150,
									hidden : true,
									dataIndex : 'updateDatetime',
									flex : 1
								}

								],
								region : 'center',
								bind : {
									store : '{eorMaintenanceList}'
								},
								flex : 0.5,
								split : true
							},
							{
								xtype : 'eor-maintenanceform',
								url : CapsPay.util.Helper.getServicePath()
										+ 'Employees.json',
								region : 'south',
								flex : 7.5,
								maxHeight : 610,
								split : true,
								collapsible : true,
								hideCollapseTool : true,
								header : false,
								reference : 'eorMaintenanceForm'
							}

					]
				});