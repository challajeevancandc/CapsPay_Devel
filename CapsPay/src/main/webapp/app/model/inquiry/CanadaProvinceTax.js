/**
 * Model for Canadian Province Tax data in Payroll History
 * CPY-3934: Support for Canadian taxes
 *
 * @author Shaun
 */

Ext.define('CapsPay.model.inquiry.CanadaProvinceTax', {
    extend: 'Ext.data.Model',
    fields: [
        { name: 'province', type: 'string' },
        { name: 'provinceTaxableGross', type: 'number' },
        { name: 'provinceWH', type: 'number' },
        { name: 'provinceTaxTotal', type: 'number' },
        { name: 'taxType', type: 'string' },
        { name: 'provinceDescription', type: 'string' }
    ]
});