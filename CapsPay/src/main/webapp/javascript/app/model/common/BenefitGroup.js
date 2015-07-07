/**
 * BenefitGroup model
 * @author svangara
 */

Ext.define('CapsPay.model.common.BenefitGroup',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'id'},
	        {name:'benefitGroup'},
	        {name:'description'},
	        {name:'deleted'}
	        ]
});