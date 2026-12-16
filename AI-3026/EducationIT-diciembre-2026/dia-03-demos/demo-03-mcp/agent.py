"""Versión de consola con aprobación automática como en el laboratorio."""
import agent_gui as demo

def approve(name, arguments):
    print(f"Aprobación automática para {name}\n{arguments}")
    return True

if __name__ == "__main__":
    demo.emit = lambda kind, text: print(text)
    demo.permission = approve
    demo.live(demo.QUESTION)
