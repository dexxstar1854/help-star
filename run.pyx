hello_list = ["hello", "hi", "hey"]
commands = [
    "x in hello_list",
    "system.speak(choice(hello_list))"
    "x in 
]

is_input = lambda a: a % 2 == 0

def run(x):
    for i in range(len(commands)):
        if is_input(i) == True:
            if eval(commands[i]):
                return commands[i + 1]
        else:
            continue