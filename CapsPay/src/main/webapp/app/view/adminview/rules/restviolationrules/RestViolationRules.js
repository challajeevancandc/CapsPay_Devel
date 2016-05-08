/**
 * Admin's rules - Rest Violation Rules view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.restviolationrules.RestViolationRules',
				{
					extend : 'Ext.container.Container',
					xtype : 'rules-restviolationrules',
					title : 'Rest Violation Rules',
					requires : [
							'Ext.container.Container',
							'Ext.grid.filters.Filters',
							'CapsPay.store.RestViolationPenaltyDuration',
							'CapsPay.store.RestViolationPenaltyPayment',
							'CapsPay.view.adminview.rules.restviolationrules.RestViolationRulesController',
							'CapsPay.view.adminview.rules.restviolationrules.RestViolationRulesModel',
							'CapsPay.view.adminview.rules.restviolationrules.RestViolationRulesForm' ],
					controller : 'rules-restviolationrules-viewctrl',
					viewModel : {
						type : 'rules-restviolationrules-viewmodel'
					},
					plugins: 'responsive',
					// added property to get the grid object and form xtype
					// dynamically
					gridReference : 'restViolationRulesGrid',
					formReference : 'restViolationRulesForm',
					// End
					layout : {
						type : 'border',
						align : 'stretch',
						pack : 'start'
					},
					items : [ {
						region : 'center',
						xtype : 'customgrid',
						enableGridFilter : true,
						reference : 'restViolationRulesGrid',
						//this model  name property is used to add  column level filter based upon model data type
						modelName : 'CapsPay.model.rules.RestViolationRules',
//						titleText : 'Rest Violation Rules',
						columns : [ {
							xtype : 'rownumberer',
							width : 40
						}, {
							text : 'Rest ViolationRule Id',
							hidden : true,
							minWidth : 100,
							flex : 1,
							dataIndex : 'restViolationRuleId'
						}, {
							text : 'Update Count',
							minWidth : 200,
							hidden:true,
							// flex : 1,
							dataIndex : 'updateCount'
						},{
							text : 'Rule Name',
							minWidth : 250,
							// flex : 1,
							dataIndex : 'ruleName',
							filterField : true
						},{
							text : 'Description',
							minWidth : 200,
							 flex : 1,
							dataIndex : 'description',
							filterField : true
						}, {
							text : 'Active',
							minWidth : 100,
							// flex : 1,
							dataIndex : 'isActive',
							filterField:{
								xtype:'combobox',
								store : [
									['=0', '0'],
									['=1', '1']
								]
							}
						}],
						bind : {
							store : '{restViolationRulesList}'
						},
						flex : 1
					}, {
						xtype : 'rules-restviolationrulesform',
						region : 'south',
						url : 'restViolationRuleController/saveOrUpdateRestViolationRule',
						 responsiveConfig: {
				             'height < 800': {
				            	 maxHeight : 400,
				            	 flex : 3
				             },

				             'height >= 800': {
				            	 maxHeight : 700
				             }
				         },
						split : true,
						collapsible : true,
						hideCollapseTool : true,
						header : false,
						isCopyBtn : false,
						permissionType : 'HgRestViolation',
						reference : 'restViolationRulesForm'
					} ]
				});