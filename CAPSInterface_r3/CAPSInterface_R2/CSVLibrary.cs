using System;
using System.Collections.Generic;
// using System.Linq;
using System.Text;

using System.Data;
using Microsoft.VisualBasic;
using System.IO;



namespace CSVLibrary
{
    public class CSVLibrary
    {
        public DataTable ParseCSV(String strInputFile, Boolean bFirstRowHasHeaders)
        {
            DataTable dtOut = new DataTable();



            Microsoft.VisualBasic.FileIO.TextFieldParser afile = new Microsoft.VisualBasic.FileIO.TextFieldParser(strInputFile);
            string[] CurrentRecord = null;
            // this array will hold each line of data
            afile.TextFieldType = Microsoft.VisualBasic.FileIO.FieldType.Delimited;
            afile.Delimiters = new string[] { "," };
            afile.HasFieldsEnclosedInQuotes = true;

            // parse the actual file
            while (!afile.EndOfData)
            {
                try
                {
#if (DEBUG_PRINT_REGULAR)
                    System.Console.WriteLine("LineNumber for reading any records: {0}", afile.LineNumber);
#endif
                    CurrentRecord = afile.ReadFields();
                    if ((bFirstRowHasHeaders) && (afile.LineNumber == 2))
                    {
                        // read first row to create column names
                        for (int i = 0; i < CurrentRecord.Length; i++)
                        {
                            DataColumn dtNew = dtOut.Columns.Add(CurrentRecord[i], Type.GetType("System.String"));
                            dtNew.AllowDBNull = true;
                        }

                    }
                    else
                    {
#if (DEBUG_PRINT_REGULAR)
                    System.Console.WriteLine("begin line number: {0}", afile.LineNumber);
                    for (int i = 0; i < CurrentRecord.Length; i++)
                    {
                        System.Console.Write(" {");
                        System.Console.Write(CurrentRecord[i]);
                        System.Console.Write("} ");

                    }
                    System.Console.WriteLine("end line number: {0}", afile.LineNumber);
#endif
                        DataRow drNew = dtOut.NewRow();
                        for (int i = 0; i < CurrentRecord.Length; i++)
                        {
                            drNew[i] = CurrentRecord[i];
                        }
                        dtOut.Rows.Add(drNew);
                        dtOut.AcceptChanges();

                    }
                }
                catch (Microsoft.VisualBasic.FileIO.MalformedLineException ex)
                {
                    System.Console.WriteLine("File Name:  {0}", strInputFile);
                    System.Console.WriteLine("MalformedLineException: {0}", ex.Message);
                    System.Console.WriteLine(afile.ErrorLine);
#if (DEBUG_BREAK_ON_EXCEPTIONS)
                    System.Diagnostics.Debugger.Break();
#endif
                }
            }
//            dgvMain.DataSource = dtOut;
            return (dtOut);
        }

    }
}
