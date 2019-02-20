#!/usr/bin/python3

import re
import sys

def main(DBG=1):
    WIKI = read_wiki_dump('genesis2_wiki.xml', DBG)
    # read_wiki_dump('tmp.xml')

    # <mediawiki xmlns="http://www.mediawiki.org/xml/export-0.10/"...
    #   <siteinfo>
    #     <sitename>Genesis2</sitename>
    #   <page>
    #     <title>Main Page</title>
    #       <text xml:space="preserve" bytes="4368">= What is Genesis2? =
    # Genesis2 is a &lt;i&gt;chip generator&lt;/i&gt; originally developed...
    # 
    # == What is a chip generator? ==
    # ...

    print("Files needed:")
    for p in WIKI.iter('page'):
        for title in p.iter('title'):
            if title.text[0:5] == "File:" : print("  " + title.text[5:999]);
    print("")
    print("")
    exit()


    for p in WIKI.iter('page'):
        for title in p.iter('title'):
            if title.text[0:5] == "File:" : continue

            print("------------------------------------------------------------------------")
            print("TITLE::"+title.text)

            filename = title.text.replace(" ", "-")
            filename = "migrated_files/" + filename + ".mediawiki"

            print("FNAME::"+filename+'\n')

            for text_field in p.iter('text'):
                text = text_field.text
                text = text.replace("&lt;", "<")
                text = text.replace("&gt;", ">")
                if DBG: print(text)

            file = open(filename, 'w')
            file.write(text + "\n")
            file.close()




    exit()




    print(WIKI)
    for m in WIKI.findall('page'):
        # print(m)
        # for p in m.iter('page'):
            # print(p)
            for t in m.iter('title'):
                print(t)
                title=t
                print("hey")
                print(title)
                print(title.text)
            for r in m.iter('revision'):
                for t in r.iter('text'):
                    print(t.text)





    print("DONE")


def read_wiki_dump(filename, DBG=1):
    import os
    import xml.etree.ElementTree
    # https://docs.python.org/3/library/xml.etree.elementtree.html
    # mydir = os.path.dirname(os.path.realpath(__file__))

    if not os.path.exists(filename):
        assert False, "Could not find wikidump file '%s'\n" % filename
    else:
        if DBG: sys.stdout.write("Found wikidump file '%s'\n\n" % filename)

    WIKI = xml.etree.ElementTree.parse(filename).getroot()
    return(WIKI)




main()
