/**
 * Admin's setup - Benefit Group detail viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.setup.benefitgroup.BenefitGroupDetailModel',
				{
					extend : 'Ext.app.ViewModel',
					requires : [ 'CapsPay.model.setup.BenefitGroup' ],
					alias : 'viewmodel.setupbenefitgroupdetailviewmodel',
					stores : {
						/* Benefit Group store declaration */
						setupOverHeadTypeList : {
							model : 'CapsPay.model.setup.BenefitGroup',
							autoLoad : false,
							autoDestroy : true,
							proxy : {
								type : 'ajax',
								url : 'benefitGroupController/getBenefitGroupList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						}
					/* declaration end */
					}
				});