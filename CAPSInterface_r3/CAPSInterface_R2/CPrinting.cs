using System;
using System.Collections.Generic;
// using System.Linq;
using System.Text;

namespace CAPSCSVInterface
{
    class CPrinting
    {
        public string ListPrinters()
        {
            System.Drawing.Printing.PrintDocument pDoc;
            pDoc = new System.Drawing.Printing.PrintDocument();
            string strReturn = "";
            foreach (string strPrinter in System.Drawing.Printing.PrinterSettings.InstalledPrinters)
            {
                pDoc.PrinterSettings.PrinterName = strPrinter;
                System.Console.WriteLine(strPrinter);
            }
            return (strReturn);
        }
    }
}
