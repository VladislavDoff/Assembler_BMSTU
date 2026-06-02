#pragma once

double get_pi(void)
{
	double fpu_pi;

	__asm {
		fldpi; Загрузить значение pi из FPU
		fstp qword ptr[fpu_pi]; Сохранить значение pi в переменной fpu_pi и извлечь его из FPU
	}

	return fpu_pi;
}

double get_half_pi(void)
{
	double fpu_pi;
	int del = 2;

	__asm {
		fldpi; Загрузить значение pi из FPU
		fild dword ptr[del]; Загрузить целочисленное значение del в стек FPU
		fdiv; Поделить pi на del и извлечь результат из стека FPU
		fstp qword ptr[fpu_pi]; Сохранить результат в переменной fpu_pi и извлечь его из стека FPU
	}

	return fpu_pi;
}


