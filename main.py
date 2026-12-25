try:
    print("loading...")
    from engine import *
    from run import *
    system = System()
    clear()
    while True:
        if data["speech-mode"]:
            word = system.hear()
        else:
            word = input("--")
        
        eval(str(run(word)))
        clear()
except (KeyboardInterrupt, SystemExit):
    pass
except BaseException as e:
    try:
        from traceback import format_exc
        print(f"{type(e).__name__} -> {str(e)}")
        if input("\nwant some details? (y/n): ").lower() == "y":
            with open("error.txt","w") as error_file:
                error_file.write(format_exc())
            input("check the \"error.txt\" file")
    except:
        pass